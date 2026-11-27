import os

iverilog_bin = r"C:\iverilog\bin"
if os.path.exists(iverilog_bin):
    os.environ["PATH"] = iverilog_bin + os.path.pathsep + os.environ["PATH"]

from cocotb_test.simulator import run

def run_simulation():
    proj_path = os.path.dirname(os.path.abspath(__file__))
    rtl_dir = os.path.join(proj_path, "rtl")
    tests_dir = os.path.join(proj_path, "tests")

    print("\n" + "="*42)
    print(" ENTER INPUT MATRIX A (ACTIVATIONS) ")
    print("="*42)
    
    r0 = input("Enter Row 0 (e.g. 1 2 3): ")
    r1 = input("Enter Row 1 (e.g. 4 5 6): ")
    r2 = input("Enter Row 2 (e.g. 7 8 9): ")
    
    # Save inputs with an absolute path so the testbench finds it from sim_build/
    matrix_file = os.path.join(proj_path, "matrix_input.txt")
    with open(matrix_file, "w") as f:
        f.write(f"{r0}\n{r1}\n{r2}\n")

    print("\n--- Running INT8 Systolic Accelerator Co-Simulation ---")
    
    run(
        verilog_sources=[
            os.path.join(rtl_dir, "processing_element.v"),
            os.path.join(rtl_dir, "systolic_array_3x3.v"),
            os.path.join(rtl_dir, "INT8_Systolic_AI_AXI_Wrapper.v")
        ],
        toplevel="INT8_Systolic_AI_AXI_Wrapper",
        module="test_systolic",
        python_search=[tests_dir],
        sim="icarus",
        extra_args=[],
        timescale="1ns/1ns"
    )

if __name__ == "__main__":
    run_simulation()