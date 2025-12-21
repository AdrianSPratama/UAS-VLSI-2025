# binary to signed decimal coverter

x = 100110111101

def bin_to_dec(x) :
    hasil = 0
    counter = 0
    panjang = len(str(x))
    for i in range(panjang-1, -1, -1) :
        if str(x)[i] == '1' :
            hasil += 2 ** counter
        counter += 1
        
    if str(x)[0] == '1' :
        hasil -= 2 ** panjang
        
    return hasil

def dec_to_bin(x) :
    if x >= 0 :
        biner = ""
        while x != 0 :
            biner = str(x % 2) + biner
            x = x // 2
        while len(biner) < 12 :
            biner = "0" + biner
    else :
        x = abs(x)
        biner = ""
        while x != 0 :
            biner = str(x % 2) + biner
            x = x // 2
        while len(biner) < 12 :
            biner = "0" + biner
            
        # two's complement
        biner_balik = ""
        for i in range(len(biner)) :
            if biner[i] == '0' :
                biner_balik += '1'
            else :
                biner_balik += '0'
        
        # tambah 1
        carry = 1
        hasil = ""
        for i in range(len(biner_balik)-1, -1, -1) :
            if biner_balik[i] == '1' and carry == 1 :
                hasil = '0' + hasil
                carry = 1
            elif biner_balik[i] == '0' and carry == 1 :
                hasil = '1' + hasil
                carry = 0
            else :
                hasil = biner_balik[i] + hasil
        biner = hasil
        
    return biner

# bin 12 bit to hex
def bin_to_hex(x) :
    hex_str = hex(int(str(x), 2))[2:]  # Convert binary string to integer, then to hex string
    while len(hex_str) < 3 :  # Ensure at least 3 hex digits for 12 bits
        hex_str = '0' + hex_str
    return hex_str.upper()

y = bin_to_dec(x)

print(y)
z = dec_to_bin(y)
print(z)

w = bin_to_hex(z)
print(w)