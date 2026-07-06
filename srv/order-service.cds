using com.orders as db from '../db/schema';

@path    : '/orders'
@requires: 'authenticated-user'
service OrderService {

    @odata.draft.enabled
    @restrict: [
        { grant: ['READ', 'CREATE', 'UPDATE', 'submit'], to: 'User', where: 'createdBy = $user' },
        { grant: ['READ', 'approve', 'reject'], to: 'Approver' },
    ]
    entity Orders as projection on db.Orders actions {
        action submit();

        @restrict: [{ grant: '*', to: 'Approver' }]
        action approve();

        @restrict: [{ grant: '*', to: 'Approver' }]
        action reject(reason : String);
    };

    @restrict: [
        { grant: ['READ', 'CREATE', 'UPDATE'], to: 'User' },
        { grant: ['READ'], to: 'Approver' },
    ]
    entity OrderItems as projection on db.OrderItems;
}

annotate OrderService.Orders with {
    createdBy    @readonly;
    modifiedBy   @readonly;
    orderNumber  @readonly;
    orderDate    @readonly @mandatory;

    customerName @mandatory;
    totalAmount  @mandatory;
};

annotate OrderService.OrderItems with {
    itemNumber @readonly;
    totalPrice @readonly;
};