# BÀI TẬP 3 (EXERCISE 3 - SLIDE 21)
## 4-BIT REGISTER WITH ASYNCHRONOUS SET AND CLOCK ENABLE
**Môn học:** Digital Signal Design (Lec 7 - Verilog Programming Tutorial)  
**Tài liệu tham khảo:** Slide 21 – 23 trong file `Lecture 7_Verilog_Programming Tutorial.pptx`

---

## 1. KHÁI NIỆM & NGUYÊN LÝ HOẠT ĐỘNG (Slide 21)

### 1.1. Mô tả mạch
- Thanh ghi 4-bit bao gồm 4 lát cắt bit (bit-slices) giống hệt nhau, mỗi lát cắt gồm 1 bộ MUX 2:1 và 1 D Flip-Flop có chân Asynchronous Set (`dff_s_gate`).
- **Asynchronous Set (`pre` - Preset không đồng bộ):**
  - Tác động trực tiếp vào chân `SET` của flip-flop, **ép ngõ ra lên mức cao ngay lập tức mà không cần chờ xung clock**.
  - Do là điều khiển bất đồng bộ (Async control), tín hiệu `pre` phải có mặt trong **danh sách nhạy (sensitivity list)**: `always @(posedge clk or posedge pre)`.
  - Tín hiệu `pre` được kiểm tra đầu tiên (`if (pre)`) $\rightarrow$ có độ ưu tiên cao nhất.
- **Clock Enable (`ce`):**
  - Điều khiển nạp dữ liệu thông qua bộ MUX 2:1. Khi `ce = 0`, thanh ghi bỏ qua dữ liệu vào `d` và giữ nguyên trạng thái cũ.

### 1.2. Phương trình đặc trưng (Key Equation)
$$D_i = \text{CE} \cdot d_i + \text{CE}' \cdot Q_i, \quad \text{SET} = \text{pre} \quad (\text{ép } Q_i = 1 \text{ tức thời})$$

---

## 2. BA MÔ HÌNH THIẾT KẾ TRONG VERILOG (Slide 22)

File nguồn: `design.sv`

### 2.1. Mô hình Gate-level / Cấu trúc (Structural)
```verilog
module reg4_aset_ce_gate (
    input            clk,
    input      [3:0] d,
    input            ce,
    input            pre,
    output     [3:0] q
);
  wire [3:0] dnext;
  genvar i;
  generate for (i = 0; i < 4; i = i + 1) begin : slice
    mux2_gate  u_mux (.a(q[i]), .b(d[i]), .s(ce), .y(dnext[i]));
    dff_s_gate u_ff  (.clk(clk), .d(dnext[i]), .set(pre), .q(q[i]));
  end endgenerate
endmodule
```

### 2.2. Mô hình Luồng dữ liệu (Data-flow)
```verilog
module reg4_aset_ce_dataflow (
    input        clk,
    input  [3:0] d,
    input        ce,
    input        pre,
    output [3:0] q
);
  wire [3:0] dnext, m;
  assign dnext = ce ? d : q;
  assign m     = pre ? 4'b1111 : (~clk ? dnext : m);
  assign q     = pre ? 4'b1111 : ( clk ? m     : q);
endmodule
```

### 2.3. Mô hình Hành vi (Behavioral - Template chuẩn của khóa học)
```verilog
module reg4_aset_ce_behav (
    input            clk,
    input      [3:0] d,
    input            ce,
    input            pre,
    output reg [3:0] q
);
  always @(posedge clk or posedge pre)
  begin
    if (pre)
      q <= 4'b1111;
    else if (ce)
      q <= d;
  end
endmodule
```

---

## 3. MÔ PHỎNG VÀ KIỂM TRA (Slide 23)

File testbench: `testbench.sv`

### 3.1. Bảng kết quả mô phỏng
```
#  18 ns |   clk  pre=0 ce=1 d=0 | q_gate=0 q_df=0 q_bh=0 |       OK
#  38 ns |   clk  pre=0 ce=1 d=a | q_gate=a q_df=a q_bh=a |       OK
#  58 ns |   clk  pre=0 ce=1 d=5 | q_gate=5 q_df=5 q_bh=5 |       OK
#  67 ns |  async pre=1 ce=0 d=3 | q_gate=f q_df=f q_bh=f |       OK
#  78 ns |   clk  pre=0 ce=0 d=3 | q_gate=f q_df=f q_bh=f |       OK
#  98 ns |   clk  pre=0 ce=1 d=c | q_gate=c q_df=c q_bh=c |       OK
# 118 ns |   clk  pre=0 ce=1 d=9 | q_gate=9 q_df=9 q_bh=9 |       OK
# RESULT: 0 mismatches -> PASS
```

### 3.2. Phân tích dạng sóng (Waveform Analysis - Slide 23)
- Tại **63 ns**, `pre` nhảy lên 1 ngay giữa chu kỳ thấp của clock (không có cạnh clock nào) $\rightarrow$ tất cả 3 mô hình đều lập tức nhảy lên `4'hF` (1111) tại 67 ns $\rightarrow$ chứng minh tính chất **asynchronous** của `pre`.
- Trong khoảng `ce = 0`, thanh ghi giữ nguyên giá trị `F` và bỏ qua dữ liệu ngõ vào `d = 3`.
