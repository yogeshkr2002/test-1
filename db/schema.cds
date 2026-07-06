namespace com.orders;

using { cuid, managed } from '@sap/cds/common';

type OrderStatus : String enum {
    Draft;
    Submitted;
    Approved;
    Rejected;
    Completed;
}

type Priority : String enum {
    Low;
    Medium;
    High;
    Urgent;
}

entity Orders : cuid, managed {

    orderNumber  : String(10);
    orderDate    : Date;
    customerName : String(100);
    totalAmount  : Decimal(15,2);
    status       : OrderStatus;
    priority     : Priority;
    deliveryDate : Date;

    items : Composition of many OrderItems
        on items.order = $self;
}

entity OrderItems : cuid, managed {

    itemNumber : Integer;
    productID  : String(20);
    quantity   : Integer;
    unitPrice  : Decimal(10,2);
    totalPrice : Decimal(12,2);

    order : Association to Orders;
}