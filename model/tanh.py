def get_lut_values(addr):
    """
    Mensimulasikan Look-Up Table (LUT) dari modul Verilog.
    Mengembalikan tuple (offset, slope).
    """
    # Mapping addr (0-63) ke (offset, slope)
    lut = {
        0:  (0, 64), 1:  (16, 64), 2:  (32, 64), 3:  (47, 64),
        4:  (63, 60), 5:  (78, 57), 6:  (92, 56), 7:  (106, 52),
        8:  (119, 47), 9:  (131, 46), 10: (142, 46), 11: (153, 41),
        12: (163, 38), 13: (172, 36), 14: (181, 30), 15: (188, 32),
        16: (195, 29), 17: (202, 22), 18: (208, 20), 19: (213, 19),
        20: (218, 15), 21: (222, 15), 22: (226, 12), 23: (229, 13),
        24: (232, 12), 25: (235, 10), 26: (237, 11), 27: (239, 11),
        28: (241, 10), 29: (243, 8),  30: (245, 0),  31: (246, 5),
        32: (247, 6),  33: (248, 6),  34: (249, 5),  35: (250, 0),
        36: (251, 0),  37: (251, 5),  38: (252, 0),  39: (252, 5),
        40: (253, 0),  41: (253, 0),  42: (253, 7),  43: (254, 0),
        44: (254, 0),  45: (254, 0),  46: (254, 6),  47: (255, 0),
        48: (255, 0),  49: (255, 0),  50: (255, 0),  51: (255, 0),
        52: (255, 0),  53: (255, 0),  54: (255, 0),  55: (255, 8)
    }
    
    # Default case (untuk addr 56-63)
    return lut.get(addr, (256, 0))

def tanh_module(val_in, width_in, frac_bits_in):
    """
    Implementasi sub-modul tanh.
    Output dalam format Q4.8 (fixed point).
    Max output (1.0) direpresentasikan sebagai 256.
    """
    
    # 1. Input Stage: Sign extraction & Absolute value
    sign = 1 if val_in < 0 else 0
    x_abs = abs(val_in)
    
    # 2. Saturation Check
    # Verilog: assign is_saturated = |x_abs[WIDTH_IN-1:FRAC_BITS_IN+2];
    # Artinya jika ada bit bernilai 1 di posisi (FRAC_BITS_IN + 2) ke atas.
    sat_threshold = 1 << (frac_bits_in + 2)
    is_saturated = x_abs >= sat_threshold
    
    # 3. LUT Stage: Address & Dx Extraction
    # Verilog: assign addr = x_abs[FRAC_BITS_IN+1:FRAC_BITS_IN-4]; (6 bit)
    shift_addr = frac_bits_in - 4
    if shift_addr >= 0:
        addr = (x_abs >> shift_addr) & 0x3F # Mask 6 bit
    else:
        addr = (x_abs << abs(shift_addr)) & 0x3F

    # Verilog: assign dx = x_abs[FRAC_BITS_IN-5:FRAC_BITS_IN-8]; (4 bit)
    shift_dx = frac_bits_in - 8
    if shift_dx >= 0:
        dx = (x_abs >> shift_dx) & 0xF # Mask 4 bit
    else:
        dx = (x_abs << abs(shift_dx)) & 0xF

    # Ambil nilai offset dan slope dari tabel
    offset, slope = get_lut_values(addr)
    
    # 4. MAC Stage
    # Verilog: assign product = slope * dx;
    product = slope * dx
    
    # Verilog: assign out_raw = {1'b0, offset} + {4'b0, product[10:6]};
    # product[10:6] sama dengan shift right 6 bit
    correction = product >> 6
    out_raw = offset + correction
    
    # 5. Output Stage
    # Verilog: out_abs = (is_saturated) ? 12'd256 : {3'b0, out_raw};
    if is_saturated:
        out_abs = 256
    else:
        out_abs = out_raw
        
    # Apply Sign (Two's complement behavior for negative)
    result = -out_abs if sign else out_abs
    return result

def activation(val_in, funct_sel, width_in=28, frac_bits_in=16):
    """
    Modul Top Level Activation.
    val_in: Integer (representasi fixed point)
    funct_sel: 0 (Tanh), 1 (Sigmoid)
    return: Integer (signed 12-bit, Q4.8 format)
    """
    
    # 1. Input Stage (Mux)
    # Verilog: assign tanh_in = (funct_sel) ? {in[WIDTH_IN-1], in[WIDTH_IN-1:1]} : in;
    # Logic ini adalah Arithmetic Right Shift (div 2) untuk Sigmoid
    if funct_sel == 1:
        # Python '>>' pada signed integer berperilaku sebagai arithmetic shift
        tanh_in = val_in >> 1 
    else:
        tanh_in = val_in
        
    # 2. Panggil Tanh Core
    tanh_out = tanh_module(tanh_in, width_in, frac_bits_in)
    
    # 3. Output Stage (Mux & Scaling)
    # Verilog: assign out = (funct_sel) ? 12'd128 + {tanh_out[11], tanh_out[11:1]} : tanh_out;
    if funct_sel == 1:
        # Sigmoid = 0.5 + (Tanh / 2)
        # 12'd128 adalah 0.5 dalam Q8 format
        # {tanh_out[11], tanh_out[11:1]} adalah arithmetic shift right
        scaled_tanh = tanh_out >> 1
        out = 128 + scaled_tanh
    else:
        out = tanh_out
        
    return out

x = -24737
res_sat = activation(x, funct_sel=0, width_in=28, frac_bits_in=16)

print(res_sat)