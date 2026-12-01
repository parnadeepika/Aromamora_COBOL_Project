       >>SOURCE FORMAT FREE
identification division.
program-id. BUILDIDX.

environment division.
input-output section.
file-control.
    select customer-source assign to "data/CUSTOMERS.txt"
        organization is line sequential.
    select invoice-source assign to "data/INVOICES.txt"
        organization is line sequential.
    select customer-file assign to "data/CUSTOMER.DAT"
        organization is indexed
        access mode is dynamic
        record key is customer-number
        alternate record key is customer-name with duplicates
        alternate record key is country with duplicates
        file status is customer-status.
    select invoice-file assign to "data/INVOICE.DAT"
        organization is indexed
        access mode is dynamic
        record key is order-number
        alternate record key is invoice-customer-number with duplicates
        file status is invoice-status.

data division.
file section.
fd customer-source.
01 customer-source-line pic x(200).
fd invoice-source.
01 invoice-source-line pic x(100).

fd customer-file.
01 customer-record.
   05 customer-number pic 9(6).
   05 customer-name pic x(25).
   05 customer-address pic x(40).
   05 country pic x(15).
   05 customer-balance pic s9(5)v99.
   05 date-of-last-order pic 9(8).

fd invoice-file.
01 invoice-record.
   05 order-number pic 9(7).
   05 invoice-customer-number pic 9(6).
   05 invoice-amount pic 9(5)v99.

working-storage section.
01 customer-status pic xx.
01 invoice-status pic xx.
01 ws-customer-id pic x(6).
01 ws-customer-name pic x(25).
01 ws-address pic x(40).
01 ws-country pic x(15).
01 ws-balance-text pic x(12).
01 ws-date pic x(8).
01 ws-order-id pic x(7).
01 ws-invoice-customer pic x(6).
01 ws-invoice-amount-text pic x(12).
01 ws-count pic 9(4) value 0.

procedure division.
main.
    open input customer-source
    open output customer-file
    if customer-status not = "00"
        display "Cannot create CUSTOMER.DAT. File status: " customer-status
        stop run
    end-if

    perform until 1 = 2
        read customer-source
            at end exit perform
        end-read
        move spaces to ws-customer-id ws-customer-name ws-address
                       ws-country ws-balance-text ws-date
        unstring customer-source-line delimited by "|"
            into ws-customer-id ws-customer-name ws-address
                 ws-country ws-balance-text ws-date
        end-unstring
        move function numval(ws-customer-id) to customer-number
        move function upper-case(ws-customer-name) to customer-name
        move ws-address to customer-address
        move function upper-case(ws-country) to country
        compute customer-balance = function numval(ws-balance-text)
        move function numval(ws-date) to date-of-last-order
        write customer-record
            invalid key display "Duplicate customer: " ws-customer-id
        end-write
        add 1 to ws-count
    end-perform
    close customer-source customer-file
    display "Customers loaded: " ws-count

    move 0 to ws-count
    open input invoice-source
    open output invoice-file
    if invoice-status not = "00"
        display "Cannot create INVOICE.DAT. File status: " invoice-status
        stop run
    end-if

    perform until 1 = 2
        read invoice-source
            at end exit perform
        end-read
        move spaces to ws-order-id ws-invoice-customer
                       ws-invoice-amount-text
        unstring invoice-source-line delimited by "|"
            into ws-order-id ws-invoice-customer
                 ws-invoice-amount-text
        end-unstring
        move function numval(ws-order-id) to order-number
        move function numval(ws-invoice-customer)
            to invoice-customer-number
        compute invoice-amount = function numval(ws-invoice-amount-text)
        write invoice-record
            invalid key display "Duplicate invoice: " ws-order-id
        end-write
        add 1 to ws-count
    end-perform
    close invoice-source invoice-file
    display "Invoices loaded: " ws-count
    display "Indexed files created in the data folder."
    stop run.
