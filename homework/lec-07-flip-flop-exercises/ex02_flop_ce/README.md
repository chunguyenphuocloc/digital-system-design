# BÀI TẬP 2 (EXERCISE 2 - SLIDE 18)
## D FLIP-FLOP WITH CLOCK ENABLE
**Môn học:** Digital Signal Design (Lec 7 - Verilog Programming Tutorial)  
**Tài liệu tham khảo:** Slide 18 – 20 trong file `Lecture 7_Verilog_Programming Tutorial.pptx`

---

## 1. KHÁI NIỆM & NGUYÊN LÝ HOẠT ĐỘNG (Slide 18)

### 1.1. Mô tả mạch
- **Clock Enable (CE)** cho phép Flip-Flop bỏ qua các cạnh xung clock không mong muốn.
  - Khi $\text{CE} = 1$: Flip-Flop nạp dữ liệu mới từ ngõ vào $d$.
  - Khi $\text{CE} = 0$: Flip-Flop giữ nguyên giá trị hiện tại $Q$.
- **Nguyên tắc vàng trong thiết kế vi mạch số (Important):**
  - **KHÔNG BAO GIỜ** dùng cổng AND để chặn clock (`clk & CE`) vì sẽ gây ra hiện tượng xung gai (glitches) và lệch pha clock (clock skew).
  - Tín hiệu cho phép (Enable) luôn phải được đưa vào **đường dữ liệu (data path)** thông qua bộ ghép kênh MUX 2:1 hồi tiếp.
- **Không có `else` trong khối nhạy cạnh:**
  - Trong khối `always @(posedge clk)`, việc thiếu nhánh `else` **KHÔNG TẠO RA LATCH** mà có nghĩa là "giữ nguyên giá trị cũ $Q$" (Hardware state retention).

### 1.2. Phương trình đặc trưng (Key Equation)
$$D = \text{CE} \cdot d + \text{CE}' \cdot Q$$
> Mạch tương đương với 1 bộ ghép kênh MUX 2:1 chọn giữa dữ liệu mới $d$ (khi $\text{CE}=1$) và dữ liệu cũ $Q$ (khi $\text{CE}=0$).

### 1.3. Bảng chân trị (Truth Table)
| clk | ce | d | Q(t+1) | Thao tác (Operation) |
|:---:|:---:|:---:|:------:|:--------------------|
| $\uparrow$ | 1 | 0 | 0 | **Load d = 0** (nạp dữ liệu 0) |
| $\uparrow$ | 1 | 1 | 1 | **Load d = 1** (nạp dữ liệu 1) |
| $\uparrow$ | 0 | x | Q(t) | **Hold** (chân CE vô hiệu hóa $\rightarrow$ giữ nguyên giá trị cũ) |
| 0, 1, $\downarrow$ | x | x | Q(t) | **Hold** (không có cạnh lên của clock $\rightarrow$ giữ nguyên) |

---

## 2. BA MÔ HÌNH THIẾT KẾ TRONG VERILOG (Slide 19)

File nguồn: `design.sv`

### 2.1. Mô hình Gate-level / Cấu trúc (Structural)
```verilog
module flop_ce_gate (
    input clk,
    input d,
    input ce,
    output q
);
  wire ce_n, t_new, t_old, dnext;
  not g_n  (ce_n, ce);
  // take new data when ce = 1
  and g_a1 (t_new, ce,   d);
  // keep old value when ce = 0
  and g_a2 (t_old, ce_n, q);
  // D = ce·d + ce'·q
  or  g_o  (dnext, t_new, t_old);
  dff_gate u_ff (
      .clk(clk),
      .d(dnext),
      .q(q)
  );
endmodule
```

### 2.2. Mô hình Luồng dữ liệu (Data-flow)
```verilog
module flop_ce_dataflow (
    input clk,
    input d,
    input ce,
    output q
);
  wire dnext, m;
  assign dnext = (ce & d) | (~ce & q);
  // master latch
  assign m = ~clk ? dnext : m;
  // slave latch
  assign q =  clk ? m     : q;
endmodule
```

### 2.3. Mô hình Hành vi (Behavioral - Template chuẩn của khóa học)
```verilog
module flop_ce_behav (
    input clk,
    input d,
    input ce,
    output reg q
);
  always @(posedge clk)
  begin
    if (ce)
      q <= d;
  end
endmodule
```

---

## 3. MÔ PHỎNG VÀ KIỂM TRA (Slide 20)

File testbench: `testbench.sv`

### 3.1. Bảng kết quả mô phỏng
```
#   time | inputs   | gate / dataflow / behavioral | check
#  18 ns | ce=1 d=0 | q_gate=0 q_df=0 q_bh=0 |       OK
#  38 ns | ce=1 d=1 | q_gate=1 q_df=1 q_bh=1 |       OK
#  58 ns | ce=0 d=0 | q_gate=1 q_df=1 q_bh=1 |       OK
#  78 ns | ce=0 d=1 | q_gate=1 q_df=1 q_bh=1 |       OK
#  98 ns | ce=0 d=0 | q_gate=1 q_df=1 q_bh=1 |       OK
# 118 ns | ce=1 d=0 | q_gate=0 q_df=0 q_bh=0 |       OK
# 138 ns | ce=1 d=1 | q_gate=1 q_df=1 q_bh=1 |       OK
# 158 ns | ce=0 d=1 | q_gate=1 q_df=1 q_bh=1 |       OK
# RESULT: 0 mismatches -> PASS
```

### 3.2. Phân tích dạng sóng (Waveform Analysis - Slide 20)
- Giữa **40 ns và 100 ns**, `ce = 0`, ngõ ra `q` giữ nguyên giá trị `1` mặc dù `d` đổi liên tục giữa 0 và 1.
- Khi `ce` quay trở lại mức `1` (tại 100 ns), cạnh lên tiếp theo của clock (110 ns) sẽ nạp giá trị mới `d = 0`.
