@echo off
title NAP CODE LAB 5 (SINGLE-CYCLE MIPS) VAO KIT DE10-STANDARD
color 0A

:MENU
cls
echo =====================================================================
echo    CONG CU NAP NHANH LAB 5 (MIPS) - KIT DE10-STANDARD (5CSXFC6D6F31C6)
echo =====================================================================
echo   1. Bai 1 (Experiment 1): Building Blocks ^& 32-Bit ALU Vectors (alu.tv)
echo   2. Bai 2 (Experiment 2): The Controller (maindec + aludec truth table)
echo   3. Bai 3 (Experiment 3): Datapath Step-by-Step (prog_d_branch / c_mem / b_alu)
echo   4. Bai 4 (Experiment 4): Complete Processor (memfile.dat - writes 7 to addr 84)
echo   5. Bai 5 (Experiment 5): Interactive Processor ^& Fibonacci (fib.dat)
echo   6. Bai 6 (Experiment 6): Extended Processor bne ^& ori (test_ext.dat)
echo   0. Thoat
echo =====================================================================
set /p choice="Nhap so thu tu bai muon nap (1-6): "

if "%choice%"=="0" exit
if "%choice%"=="" goto MENU

set SOF_FILE=%~dp0lab5_e%choice%_de10.sof
if not exist "%SOF_FILE%" (
    echo [LOI] Khong tim thay file: %SOF_FILE%
    pause
    goto MENU
)

echo.
echo Dang nap file lab5_e%choice%_de10.sof vao kit DE10-Standard...
"C:\altera_lite\25.1std\quartus\bin64\quartus_pgm.exe" -c "DE-SoC [USB-1]" -m JTAG -o "p;%SOF_FILE%@2"
echo.
echo =====================================================================
echo   DA NAP XONG BAI %choice%! HAY KIEM TRA TREN KIT DE10-STANDARD.
echo =====================================================================
pause
goto MENU
