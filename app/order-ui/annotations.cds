using OrderService as service from '../../srv/order-service';

// ---------------------------------------------------------------------
// Value -> Criticality mapping.
// The standard UI vocabulary only ships 4 base colors (Negative=Red,
// Critical=Yellow/Orange, Positive=Green, Neutral=Grey), so Priority's
// Medium and High both render with the "Critical" color - there is no
// separate native "Orange" level distinct from "Critical" yellow.
// ---------------------------------------------------------------------
annotate service.Orders with {
    status   @(
        UI.ValueCriticality : [
            { Value : 'Draft',     Criticality : #Neutral  },
            { Value : 'Submitted', Criticality : #Critical },
            { Value : 'Approved',  Criticality : #Positive },
            { Value : 'Rejected',  Criticality : #Negative },
            { Value : 'Completed', Criticality : #Positive },
        ]
    );

    priority @(
        UI.ValueCriticality : [
            { Value : 'Low',    Criticality : #Positive },
            { Value : 'Medium', Criticality : #Critical },
            { Value : 'High',   Criticality : #Critical },
            { Value : 'Urgent', Criticality : #Negative },
        ]
    );
};

// ---------------------------------------------------------------------
// List Report
// ---------------------------------------------------------------------
annotate service.Orders with @(

    UI.SelectionFields : [
        orderNumber,
        customerName,
        status,
        orderDate,
    ],

    UI.LineItem : [
        {
            $Type : 'UI.DataField',
            Value : orderNumber,
            Label : 'Order Number',
        },
        {
            $Type : 'UI.DataField',
            Value : customerName,
            Label : 'Customer Name',
        },
        {
            $Type : 'UI.DataField',
            Value : orderDate,
            Label : 'Order Date',
        },
        {
            $Type : 'UI.DataField',
            Value : totalAmount,
            Label : 'Total Amount',
        },
        {
            $Type : 'UI.DataField',
            Value : status,
            Label : 'Status',
        },
        {
            $Type : 'UI.DataField',
            Value : priority,
            Label : 'Priority',
        },
        {
            $Type  : 'UI.DataFieldForAction',
            Action : 'OrderService.submit',
            Label  : 'Submit',
            ![@UI.Hidden] : { $edmJson: { $Ne: [ {$Path: 'status'}, {$String: 'Draft'} ] } },
        },
    ],
);

// ---------------------------------------------------------------------
// Object Page - Header
// ---------------------------------------------------------------------
annotate service.Orders with @(

    UI.HeaderInfo : {
        TypeName       : 'Order',
        TypeNamePlural : 'Orders',
        Title          : { $Type : 'UI.DataField', Value : orderNumber },
        Description    : { $Type : 'UI.DataField', Value : customerName },
    },

    UI.HeaderFacets : [
        {
            $Type  : 'UI.ReferenceFacet',
            ID     : 'StatusFacet',
            Label  : 'Status',
            Target : '@UI.FieldGroup#StatusGroup',
        },
        {
            $Type  : 'UI.ReferenceFacet',
            ID     : 'TotalAmountFacet',
            Label  : 'Total Amount',
            Target : '@UI.DataPoint#TotalAmountKPI',
        },
        {
            $Type  : 'UI.ReferenceFacet',
            ID     : 'DatesFacet',
            Label  : 'Dates',
            Target : '@UI.FieldGroup#DatesGroup',
        },
        {
            $Type  : 'UI.ReferenceFacet',
            ID     : 'PriorityFacet',
            Label  : 'Priority',
            Target : '@UI.FieldGroup#PriorityGroup',
        },
    ],

    UI.DataPoint #TotalAmountKPI : {
        Value : totalAmount,
        Title : 'Total Amount',
    },

    UI.FieldGroup #StatusGroup : {
        Data : [
            { $Type : 'UI.DataField', Value : status, Label : 'Status' },
        ],
    },

    UI.FieldGroup #DatesGroup : {
        Data : [
            { $Type : 'UI.DataField', Value : orderDate, Label : 'Order Date' },
            { $Type : 'UI.DataField', Value : deliveryDate, Label : 'Delivery Date' },
        ],
    },

    UI.FieldGroup #PriorityGroup : {
        Data : [
            { $Type : 'UI.DataField', Value : priority, Label : 'Priority' },
        ],
    },

    // ---------------------------------------------------------------------
    // Object Page - Sections
    // ---------------------------------------------------------------------
    UI.FieldGroup #GeneralInfo : {
        Data : [
            { $Type : 'UI.DataField', Value : customerName, Label : 'Customer Name' },
            { $Type : 'UI.DataField', Value : orderDate, Label : 'Order Date' },
            { $Type : 'UI.DataField', Value : deliveryDate, Label : 'Delivery Date' },
            { $Type : 'UI.DataField', Value : priority, Label : 'Priority' },
            { $Type : 'UI.DataField', Value : status, Label : 'Status' },
        ],
    },

    UI.Facets : [
        {
            $Type  : 'UI.ReferenceFacet',
            ID     : 'GeneralInfoFacet',
            Label  : 'General Information',
            Target : '@UI.FieldGroup#GeneralInfo',
        },
        {
            $Type  : 'UI.ReferenceFacet',
            ID     : 'OrderItemsFacet',
            Label  : 'Order Items',
            Target : 'items/@UI.LineItem',
        },
    ],

    // ---------------------------------------------------------------------
    // Object Page - Footer Actions
    // ---------------------------------------------------------------------
    UI.Identification : [
        {
            $Type       : 'UI.DataFieldForAction',
            Action      : 'OrderService.submit',
            Label       : 'Submit',
            Determining : true,
            ![@UI.Hidden] : { $edmJson: { $Ne: [ {$Path: 'status'}, {$String: 'Draft'} ] } },
        },
        {
            $Type       : 'UI.DataFieldForAction',
            Action      : 'OrderService.approve',
            Label       : 'Approve',
            Determining : true,
            ![@UI.Hidden] : { $edmJson: { $Ne: [ {$Path: 'status'}, {$String: 'Submitted'} ] } },
        },
        {
            $Type       : 'UI.DataFieldForAction',
            Action      : 'OrderService.reject',
            Label       : 'Reject',
            Determining : true,
            ![@UI.Hidden] : { $edmJson: { $Ne: [ {$Path: 'status'}, {$String: 'Submitted'} ] } },
        },
    ],
);

// ---------------------------------------------------------------------
// Object Page - Order Items table section
// ---------------------------------------------------------------------
annotate service.OrderItems with @(
    UI.LineItem : [
        { $Type : 'UI.DataField', Value : productID, Label : 'Product ID' },
        { $Type : 'UI.DataField', Value : quantity, Label : 'Quantity' },
        { $Type : 'UI.DataField', Value : unitPrice, Label : 'Unit Price' },
        { $Type : 'UI.DataField', Value : totalPrice, Label : 'Total Price' },
    ],
);
