# Aromamora Outstanding Invoices Report

## What this project does
1. Reads sequential customer and invoice text files in `data/`.
2. `BUILDIDX.cob` converts them into indexed files:
   - `data/CUSTOMER.DAT`
   - `data/INVOICE.DAT`
3. `OUTRPT.cob` reads the indexed files, sorts unpaid invoices by customer name, and uses the COBOL Report Writer to create the report.

## Important
This is a GnuCOBOL implementation. Use GnuCOBOL 3.2 or later and compile in free-format mode. The Report Writer is a supported GnuCOBOL feature (version 3.0+).

The report source is an instructional starter implementation of the exercise. Depending on the exact GnuCOBOL build and report-writer syntax accepted by that build, minor compiler adjustments may be needed. The exercise's original specification does not provide test files, so the supplied data is sample data created for this project.

## Folder structure
- `src/BUILDIDX.cob` - sequential-to-indexed conversion
- `src/OUTRPT.cob` - indexed-file sort and Report Writer output
- `data/CUSTOMERS.txt` - sample customer input
- `data/INVOICES.txt` - sample unpaid invoice input
- `output/` - generated report output

## Run on Windows in VS Code

### 1. Install GnuCOBOL
Install GnuCOBOL 3.2 using the Windows all-in-one installer linked from the SuperBOL getting-started guide:
https://superbol.eu/en/solutions/superbol-studio/get-started/

During installation, include the C compiler/runtime components offered by the installer. Add GnuCOBOL to PATH if the installer offers that option.

### 2. Verify compiler
Open VS Code, open Terminal > New Terminal, and run:
```powershell
cobc --version
```
If Windows says `cobc` is not recognized, close and reopen VS Code after installation. If it still fails, add the GnuCOBOL `bin` folder to Windows PATH.

### 3. Open the project
Extract the ZIP. In VS Code choose File > Open Folder and select `Aromamora_COBOL_Project`.

### 4. Create output folder
In the VS Code terminal:
```powershell
New-Item -ItemType Directory -Force output
```

### 5. Compile the converter
```powershell
cobc -x -free -Wall -o buildidx.exe src/BUILDIDX.cob
```

### 6. Build the indexed files
```powershell
.uildidx.exe
```
Expected messages:
```text
Customers loaded: 5
Invoices loaded: 7
Indexed files created in the data folder.
```

### 7. Compile the report program
```powershell
cobc -x -free -Wall -o outrpt.exe src/OUTRPT.cob
```

### 8. Run the report program
```powershell
.\outrpt.exe
```

### 9. View the report
The report is written to `output/OUTSTANDING-REPORT.txt`.

## Sample input format

`CUSTOMERS.txt` fields are pipe-separated:
Customer-number|Customer-name|Address|Country|Balance|YYYYMMDD

`INVOICES.txt` fields are pipe-separated:
Order-number|Customer-number|Invoice-amount

Keep the field order and numeric formats unchanged when adding test records.

## Concepts demonstrated
- `ORGANIZATION IS INDEXED`
- Primary and alternate keys with duplicates
- `READ`, `START`, `WRITE`
- Sequential-to-indexed conversion
- `SORT`, `RELEASE`, `RETURN`
- Report Writer: `RD`, `REPORT SECTION`, `INITIATE`, `GENERATE`, `TERMINATE`
- Page headings, detail lines, control footing and report footing
