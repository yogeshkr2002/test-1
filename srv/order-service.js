const cds = require('@sap/cds');

let seq = null;

async function nextOrderNumber(Orders) {
    if (seq === null) {
        const rows = await SELECT.from(Orders).columns('orderNumber');
        const nums = rows
            .map(r => parseInt(String(r.orderNumber || '').replace('ORD-', ''), 10))
            .filter(n => !isNaN(n));
        seq = (nums.length ? Math.max(...nums) : 0) + 1;
    }
    return 'ORD-' + String(seq++).padStart(5, '0');
}

async function recomputeTotals(OrderItemsTarget, OrdersTarget, orderId) {
    const items = await SELECT.from(OrderItemsTarget).where({ order_ID: orderId });

    for (const item of items) {
        const totalPrice = (item.quantity || 0) * (item.unitPrice || 0);
        if (item.totalPrice !== totalPrice) {
            await UPDATE(OrderItemsTarget).set({ totalPrice }).where({ ID: item.ID });
        }
    }

    const totalAmount = items.reduce((s, i) => s + (i.quantity || 0) * (i.unitPrice || 0), 0);
    await UPDATE(OrdersTarget).set({ totalAmount }).where({ ID: orderId });
}

module.exports = cds.service.impl(function () {

    const { Orders, OrderItems } = this.entities;

    this.before('CREATE', [Orders, Orders.drafts], async req => {
        req.data.orderNumber ??= await nextOrderNumber(Orders);
        req.data.status ??= 'Draft';
        req.data.totalAmount ??= 0;
    });

    // While editing a draft, items live in the OrderItems.drafts shadow
    // table (a different target than the active OrderItems entity), so both
    // variants need to be covered to keep totalPrice/totalAmount in sync
    // before the draft is activated.
    this.before(['CREATE', 'UPDATE'], [OrderItems, OrderItems.drafts], req => {
        req.data.totalPrice = (req.data.quantity || 0) * (req.data.unitPrice || 0);
    });

    this.after(['CREATE', 'UPDATE'], OrderItems.drafts, async (_, req) => {
        const orderId = req.data.order_ID;
        if (orderId) await recomputeTotals(OrderItems.drafts, Orders.drafts, orderId);
    });

    this.after(['CREATE', 'UPDATE'], OrderItems, async (_, req) => {
        const orderId = req.data.order_ID;
        if (orderId) await recomputeTotals(OrderItems, Orders, orderId);
    });

    this.before('DELETE', [OrderItems, OrderItems.drafts], async req => {
        req._deletedItem = await SELECT.one.from(req.target).where(req.params[0]);
    });

    this.after('DELETE', OrderItems.drafts, async (_, req) => {
        const orderId = req._deletedItem?.order_ID;
        if (orderId) await recomputeTotals(OrderItems.drafts, Orders.drafts, orderId);
    });

    this.after('DELETE', OrderItems, async (_, req) => {
        const orderId = req._deletedItem?.order_ID;
        if (orderId) await recomputeTotals(OrderItems, Orders, orderId);
    });

    this.on('submit', Orders, async req => {
        const order = await SELECT.one.from(Orders).where(req.params[0]);
        if (!order) return req.error(404, 'Order not found');

        if (order.status !== 'Draft')
            return req.error(400, 'Only orders in Draft status can be submitted');

        const items = await SELECT.from(OrderItems).where({ order_ID: order.ID });
        if (!items.length)
            return req.error(400, 'Order must have at least 1 item');
        if (!(order.totalAmount > 0))
            return req.error(400, 'Order totalAmount must be greater than 0');

        await UPDATE(Orders)
            .set({ status: 'Submitted' })
            .where(req.params[0]);

        return true;
    });

    this.on('approve', Orders, async req => {
        const order = await SELECT.one.from(Orders).where(req.params[0]);
        if (!order) return req.error(404, 'Order not found');

        if (order.status !== 'Submitted')
            return req.error(400, 'Only submitted orders can be approved');

        await UPDATE(Orders)
            .set({ status: 'Approved' })
            .where(req.params[0]);

        return true;
    });

    this.on('reject', Orders, async req => {
        const order = await SELECT.one.from(Orders).where(req.params[0]);
        if (!order) return req.error(404, 'Order not found');

        if (order.status !== 'Submitted')
            return req.error(400, 'Only submitted orders can be rejected');

        await UPDATE(Orders)
            .set({ status: 'Rejected' })
            .where(req.params[0]);

        return true;
    });

});
