       >>SOURCE FORMAT FREE
identification division.
program-id. OUTRPT.

environment division.
input-output section.
file-control.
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
    select sort-work assign to "SORTWORK".
    select report-file assign to "output/OUTSTANDING-REPORT.txt"
        organization is line sequential.

data division.
file section.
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

sd sort-work.
01 sort-record.
   05 sort-customer-name pic x(25).
   05 sort-customer-number pic 9(6).
   05 sort-order-number pic 9(7).
   05 sort-invoice-amount pic 9(5)v99.
   05 sort-customer-balance pic s9(5)v99.

fd report-file
    report is outstanding-report.
01 report-line pic x(100).

working-storage section.
01 customer-status pic xx.
01 invoice-status pic xx.
01 ws-customer-key pic 9(6).
01 ws-page-number pic ZZZ9.
01 ws-money pic $$$,$$9.99.
01 ws-total pic 9(9)v99 value 0.
01 ws-customer-total pic 9(7)v99 value 0.
01 ws-programmer pic x(25) value "YOUR NAME".
01 ws-eof pic x value "N".

report section.
rd outstanding-report
    page limit is 60 lines
    heading 1
    first detail 10
    last detail 48
    footing 56.
01 page-heading type page heading.
   05 line 1.
      10 column 25 pic x(20) value "AROMAMORA".
      10 column 75 pic x(10) value "PAGE".
      10 column 86 pic ZZZ9 source page-counter.
   05 line 2.
      10 column 25 pic x(32) value "OUTSTANDING INVOICES REPORT".
   05 line 3.
      10 column 1 pic x(12) value "PROGRAMMER:".
      10 column 14 pic x(25) source ws-programmer.
   05 line 5.
      10 column 1 pic x(12) value "CUSTOMER NAME".
      10 column 30 pic x(14) value "CUSTOMER NUMBER".
      10 column 50 pic x(12) value "ORDER NUMBER".
      10 column 72 pic x(15) value "INVOICE AMOUNT".
01 invoice-detail type detail.
   05 line plus 1.
      10 column 1 pic x(25) source sort-customer-name.
      10 column 30 pic 9(6) source sort-customer-number.
      10 column 50 pic 9(7) source sort-order-number.
      10 column 72 pic $$$,$$9.99 source sort-invoice-amount.
01 customer-footing type control footing sort-customer-number.
   05 line plus 1.
      10 column 1 pic x(22) value "CUSTOMER BALANCE:".
      10 column 25 pic $$$,$$9.99 source sort-customer-balance.
01 report-footing type report footing.
   05 line plus 2.
      10 column 1 pic x(26) value "TOTAL AMOUNT OUTSTANDING:".
      10 column 30 pic $$$,$$9.99 sum sort-invoice-amount.
   05 line plus 3.
      10 column 1 pic x(22) value "END OF REPORT".

procedure division.
main.
    open input customer-file invoice-file
    if customer-status not = "00"
        display "Error opening customer indexed file: " customer-status
        stop run
    end-if
    if invoice-status not = "00"
        display "Error opening invoice indexed file: " invoice-status
        stop run
    end-if

    open output report-file
    initiate outstanding-report

    sort sort-work on ascending key sort-customer-name
        sort-customer-number sort-order-number
        input procedure is load-sort
        output procedure is write-report

    terminate outstanding-report
    close report-file customer-file invoice-file
    display "Report created: output/OUTSTANDING-REPORT.txt"
    stop run.

load-sort.
    move 0 to order-number
    start invoice-file key is greater than or equal to order-number
        invalid key continue
    end-start
    perform until 1 = 2
        read invoice-file next record
            at end exit perform
        end-read
        move invoice-customer-number to ws-customer-key
        move ws-customer-key to customer-number
        read customer-file
            invalid key
                display "Customer not found for invoice: " order-number
            not invalid key
                move customer-name to sort-customer-name
                move customer-number to sort-customer-number
                move order-number to sort-order-number
                move invoice-amount to sort-invoice-amount
                move customer-balance to sort-customer-balance
                release sort-record
        end-read
    end-perform.

write-report.
    perform until 1 = 2
        return sort-work
            at end exit perform
        end-return
        generate invoice-detail
    end-perform.
