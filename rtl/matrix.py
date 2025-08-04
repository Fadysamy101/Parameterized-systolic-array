def multiply_matrices(A, B):
    """
    Multiply two matrices A and B of any compatible size.
    
    Args:
        A: First matrix (list of lists)
        B: Second matrix (list of lists)
    
    Returns:
        Result matrix (list of lists) or None if multiplication is not possible
    """
    # Check if matrices are valid
    if not A or not B or not A[0] or not B[0]:
        return None
    
    # Get dimensions
    rows_A = len(A)
    cols_A = len(A[0])
    rows_B = len(B)
    cols_B = len(B[0])
    
    # Check if multiplication is possible
    if cols_A != rows_B:
        return None
    
    # Initialize result matrix with zeros
    result = [[0 for _ in range(cols_B)] for _ in range(rows_A)]
    
    # Perform matrix multiplication
    for i in range(rows_A):
        for j in range(cols_B):
            for k in range(cols_A):
                result[i][j] += A[i][k] * B[k][j]
    
    return result

def hex_to_matrix_row(hex_value, n_size=5, datawidth=16):
    """
    Convert a hex value to a matrix row.
    The hex value contains n_size elements, each datawidth bits wide.
    For 5 elements of 16 bits each = 80 bits total
    Elements are packed MSB first (element 0 in highest bits)
    """
    row = []
    for i in range(n_size):
        # Extract each 16-bit element (MSB first packing)
        shift = (n_size - 1 - i) * datawidth
        element = (hex_value >> shift) & ((1 << datawidth) - 1)
        # Convert to signed 16-bit integer if MSB is set
        if element >= (1 << (datawidth - 1)):
            element -= (1 << datawidth)
        row.append(element)
    return row

def print_matrix(matrix, name):
    """Print matrix in a nice format"""
    print(f"\n{name}:")
    for row in matrix:
        print([f"{x:6d}" for x in row])

def print_matrix_hex(matrix, name):
    """Print matrix in hexadecimal format"""
    print(f"\n{name} (Hexadecimal):")
    for row in matrix:
        hex_row = []
        for val in row:
            if val < 0:
                # Handle negative numbers in 2's complement for display
                hex_val = val & 0xFFFFFFFF  # Mask to 32-bit for display
                hex_row.append(f"0x{hex_val:08X}")
            else:
                hex_row.append(f"0x{val:08X}")
        print(hex_row)

def print_hex_breakdown(hex_value, name):
    """Show how hex value breaks down into 5 elements"""
    row = hex_to_matrix_row(hex_value)
    print(f"{name} = 0x{hex_value:014X} -> {row}")

# Test Cases with 5x5 matrices (5 elements per row, 16 bits each)
print("=== 5x5 Matrix Multiplication Test Cases (N_SIZE=5, DATAWIDTH=16) ===")

# Test Case 1: Simple pattern
print("\n" + "="*60)
print("TEST CASE 1: Simple Pattern")
print("="*60)

# Test Cases with 5x5 matrices (N_SIZE=5, DATAWIDTH=16)
# Both matrices have the same sequential pattern [1-25]
# Matrix A input by rows (left to right)
# Matrix B input by columns (top to bottom)
print("=== 5x5 Matrix Multiplication Test Cases (N_SIZE=5, DATAWIDTH=16) ===")

# Test Case 1: Sequential pattern (both matrices are the same)
print("\n" + "="*60)
print("TEST CASE 1: Sequential Pattern A × A")
print("="*60)

# Matrix A inputs (by rows)
matrix_a_inputs_1 = [
    0x0001000200030004_0005,  # Row 1: [1, 2, 3, 4, 5]
    0x0006000700080009_000A,  # Row 2: [6, 7, 8, 9, 10] 
    0x000B000C000D000E_000F,  # Row 3: [11, 12, 13, 14, 15]
    0x0010001100120013_0014,  # Row 4: [16, 17, 18, 19, 20]
    0x0015001600170018_0019   # Row 5: [21, 22, 23, 24, 25]
]

# Matrix B inputs (by columns) - same matrix but input column-wise
matrix_b_inputs_1 = [
    0x00010006000B0010_0015,  # Col 1: [1, 6, 11, 16, 21]
    0x00020007000C0011_0016,  # Col 2: [2, 7, 12, 17, 22]
    0x00030008000D0012_0017,  # Col 3: [3, 8, 13, 18, 23]
    0x00040009000E0013_0018,  # Col 4: [4, 9, 14, 19, 24]
    0x0005000A000F0014_0019   # Col 5: [5, 10, 15, 20, 25]
]

matrix_a_1 = []
matrix_b_1 = []

print("Matrix A input breakdown (by rows):")
for i, hex_val in enumerate(matrix_a_inputs_1):
    print_hex_breakdown(hex_val, f"Row {i+1}")
    matrix_a_1.append(hex_to_matrix_row(hex_val))

print("\nMatrix B input breakdown (by columns, but showing final matrix):")
for i, hex_val in enumerate(matrix_b_inputs_1):
    print_hex_breakdown(hex_val, f"Col {i+1}")

# Build Matrix B from column inputs
matrix_b_1 = [[0 for _ in range(5)] for _ in range(5)]
for col_idx, hex_val in enumerate(matrix_b_inputs_1):
    column = hex_to_matrix_row(hex_val)
    for row_idx in range(5):
        matrix_b_1[row_idx][col_idx] = column[row_idx]

print_matrix(matrix_a_1, "Matrix A")
print_matrix(matrix_b_1, "Matrix B")

result_1 = multiply_matrices(matrix_a_1, matrix_b_1)
print_matrix(result_1, "Result A × B")
print_matrix_hex(result_1, "Result A × B")

# Test Case 2: Identity-like pattern
print("\n" + "="*60)
print("TEST CASE 2: Identity Matrix × Diagonal Matrix")
print("="*60)

matrix_a_inputs_2 = [
    0x0000000000000001000,  # [1, 0, 0, 0, 0]
    0x0000000000010000000,  # [0, 1, 0, 0, 0]
    0x0000000100000000000,  # [0, 0, 1, 0, 0]
    0x0001000000000000000,  # [0, 0, 0, 1, 0]
    0x0000000000000000001   # [0, 0, 0, 0, 1]
]

matrix_b_inputs_2 = [
    0x0000000000000002000,  # [2, 0, 0, 0, 0]
    0x0000000000030000000,  # [0, 3, 0, 0, 0]
    0x0000000400000000000,  # [0, 0, 4, 0, 0]
    0x0005000000000000000,  # [0, 0, 0, 5, 0]
    0x0000000000000000006   # [0, 0, 0, 0, 6]
]

matrix_a_2 = []
matrix_b_2 = []

print("Matrix A input breakdown:")
for i, hex_val in enumerate(matrix_a_inputs_2):
    print_hex_breakdown(hex_val, f"Row {i+1}")
    matrix_a_2.append(hex_to_matrix_row(hex_val))

print("\nMatrix B input breakdown:")
for i, hex_val in enumerate(matrix_b_inputs_2):
    print_hex_breakdown(hex_val, f"Row {i+1}")
    matrix_b_2.append(hex_to_matrix_row(hex_val))

print_matrix(matrix_a_2, "Matrix A")
print_matrix(matrix_b_2, "Matrix B")

result_2 = multiply_matrices(matrix_a_2, matrix_b_2)
print_matrix(result_2, "Result A × B")
print_matrix_hex(result_2, "Result A × B")

# Test Case 3: All ones matrix
print("\n" + "="*60)
print("TEST CASE 3: All Ones Matrix × All Ones Matrix")
print("="*60)

# Matrix A: All ones (by rows)
matrix_a_inputs_3 = [
    0x0001000100010001_0001,  # Row 1: [1, 1, 1, 1, 1]
    0x0001000100010001_0001,  # Row 2: [1, 1, 1, 1, 1]
    0x0001000100010001_0001,  # Row 3: [1, 1, 1, 1, 1]
    0x0001000100010001_0001,  # Row 4: [1, 1, 1, 1, 1]
    0x0001000100010001_0001   # Row 5: [1, 1, 1, 1, 1]
]

# Matrix B: All ones (by columns)
matrix_b_inputs_3 = [
    0x0001000100010001_0001,  # Col 1: [1, 1, 1, 1, 1]
    0x0001000100010001_0001,  # Col 2: [1, 1, 1, 1, 1]
    0x0001000100010001_0001,  # Col 3: [1, 1, 1, 1, 1]
    0x0001000100010001_0001,  # Col 4: [1, 1, 1, 1, 1]
    0x0001000100010001_0001   # Col 5: [1, 1, 1, 1, 1]
]

matrix_a_3 = []
matrix_b_3 = []

print("Matrix A input breakdown (All ones by rows):")
for i, hex_val in enumerate(matrix_a_inputs_3):
    print_hex_breakdown(hex_val, f"Row {i+1}")
    matrix_a_3.append(hex_to_matrix_row(hex_val))

print("\nMatrix B input breakdown (All ones by columns):")
for i, hex_val in enumerate(matrix_b_inputs_3):
    print_hex_breakdown(hex_val, f"Col {i+1}")

# Build Matrix B from column inputs
matrix_b_3 = [[0 for _ in range(5)] for _ in range(5)]
for col_idx, hex_val in enumerate(matrix_b_inputs_3):
    column = hex_to_matrix_row(hex_val)
    for row_idx in range(5):
        matrix_b_3[row_idx][col_idx] = column[row_idx]

print_matrix(matrix_a_3, "Matrix A")
print_matrix(matrix_b_3, "Matrix B")

result_3 = multiply_matrices(matrix_a_3, matrix_b_3)
print_matrix(result_3, "Result A × B")
print_matrix_hex(result_3, "Result A × B")

# Remove test cases 4 and 5 for now and update the ending
print("\n" + "="*60)
print("SYSTEMVERILOG TESTBENCH FORMAT:")
print("="*60)

print("\n// Test Case 1: Sequential Pattern")
print("matrix_a_in = 80'h0001000200030004_0005;  // Row 1: [1, 2, 3, 4, 5]")
print("matrix_b_in = 80'h00010006000B0010_0015;  // Col 1: [1, 6, 11, 16, 21]")
print("@(negedge clk);")
print("matrix_a_in = 80'h0006000700080009_000A;  // Row 2: [6, 7, 8, 9, 10]")
print("matrix_b_in = 80'h00020007000C0011_0016;  // Col 2: [2, 7, 12, 17, 22]")
print("@(negedge clk);")
print("matrix_a_in = 80'h000B000C000D000E_000F;  // Row 3: [11, 12, 13, 14, 15]")
print("matrix_b_in = 80'h00030008000D0012_0017;  // Col 3: [3, 8, 13, 18, 23]")
print("@(negedge clk);")
print("matrix_a_in = 80'h0010001100120013_0014;  // Row 4: [16, 17, 18, 19, 20]")
print("matrix_b_in = 80'h00040009000E0013_0018;  // Col 4: [4, 9, 14, 19, 24]")
print("@(negedge clk);")
print("matrix_a_in = 80'h0015001600170018_0019;  // Row 5: [21, 22, 23, 24, 25]")
print("matrix_b_in = 80'h0005000A000F0014_0019;  // Col 5: [5, 10, 15, 20, 25]")
print("@(negedge clk);")

print("\n" + "="*60)
print("ALL TEST CASES COMPLETED")
print("Note: Matrix A input by rows, Matrix B input by columns")
print("Each input is 80 bits (5 elements × 16 bits each, MSB first)")
print("="*60)