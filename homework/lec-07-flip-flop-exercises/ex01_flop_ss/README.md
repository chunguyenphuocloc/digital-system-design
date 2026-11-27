# BÀI TẬP 1 (EXERCISE 1 - SLIDE 15)
## D FLIP-FLOP WITH SYNCHRONOUS SET
**Môn học:** Digital Signal Design (Lec 7 - Verilog Programming Tutorial)  
**Tài liệu tham khảo:** Slide 15 – 17 trong file `Lecture 7_Verilog_Programming Tutorial.pptx`

---

## 1. KHÁI NIỆM & NGUYÊN LÝ HOẠT ĐỘNG (Slide 15)

### 1.1. Mô tả mạch
- **D Flip-Flop with Synchronous Set (DFF-SS)** là D flip-flop có thêm ngõ vào điều khiển kích hoạt đồng bộ (Synchronous Set - ký hiệu là `s`).
- **Synchronous Set** là một phần của logic trạng thái kế tiếp (next-state logic) đưa vào ngõ `D` của flip-flop.
- Khác với **Asynchronous Set** (tác động lập tức không cần clock), **Synchronous Set chỉ có tác dụng tại cạnh lên của xung clock ($\uparrow$)**.
- **Độ ưu tiên (Priority):** Tín hiệu `s` có độ ưu tiên cao hơn dữ liệu `d`. Nếu `s = 1` tại cạnh lên của clock thì $Q(t+1) = 1$ bất kể giá trị của `d`.

### 1.2. Phương trình đặc trưng (Key Equation)
$$D = S + S' \cdot d = S + d$$
> Logic trạng thái kế tiếp chỉ cần đúng **1 cổng OR 2 ngõ vào** nối vào ngõ vào `D` của một D-FF chuẩn.

### 1.3. Bảng chân trị (Truth Table)
| clk | s | d | Q(t+1) | Thao tác (Operation) |
|:---:|:---:|:---:|:------:|:--------------------|
| $\uparrow$ | 1 | x | 1 | **Synchronous set** (ép lên 1 theo xung clock) |
| $\uparrow$ | 0 | 0 | 0 | **Load d = 0** (nạp dữ liệu 0) |
| $\uparrow$ | 0 | 1 | 1 | **Load d = 1** (nạp dữ liệu 1) |
| 0, 1, $\downarrow$ | x | x | Q(t) | **Hold** (giữ nguyên trạng thái khi không có cạnh lên) |

---

## 2. BA MÔ HÌNH THIẾT KẾ TRONG VERILOG (Slide 16)

File nguồn: `design.sv`

### 2.1. Mô hình Gate-level / Cấu trúc (Structural)
Sử dụng cổng logic nguyên thủy `or` và tế bào `dff_gate`:
```verilog
module flop_ss_gate (
    input  clk,
    input  d,
    input  s,
    output q
);
  wire dnext;
  or  g_or (dnext, s, d);
  dff_gate u_ff (
      .clk(clk),
      .d(dnext),
      .q(q)
  );
endmodule
```

### 2.2. Mô hình Luồng dữ liệu (Data-flow)
Sử dụng phép gán liên tục `assign` và cặp chốt Master/Slave để lưu trữ:
```verilog
module flop_ss_dataflow (
    input  clk,
    input  d,
    input  s,
    output q
);
  wire dnext, m;
  // next-state equation
  assign dnext = s | d;
  assign m = ~clk ? dnext : m;  // master latch
  assign q =  clk ? m     : q;  // slave latch
endmodule
```

### 2.3. Mô hình Hành vi (Behavioral - Template chuẩn của khóa học)
Mô hình chuẩn được các công cụ tổng hợp (Synthesis) khuyên dùng:
```verilog
module flop_ss_behav (
    input      clk,
    input      d,
    input      s,
    output reg q
);
  always @(posedge clk)
  begin
    if (s)
      q <= 1'b1;
    else
      q <= d;
  end
endmodule
```

---

## 3. MÔ PHỎNG VÀ KIỂM TRA (TESTBENCH & SIMULATION) (Slide 10 & 17)

File testbench: `testbench.sv`

### 3.1. Phương pháp Testbench (Slide 10)
- **Chu kỳ xung clock:** 20 ns (50 MHz), bắt đầu từ mức 0.
- **Kích thích (Stimulus):** Các tín hiệu ngõ vào `s` và `d` thay đổi tại **cạnh xuống** (falling edge: 0 ns, 20 ns, 40 ns, 60 ns, ...).
- **Bộ kiểm tra (Checker):** Đọc và so sánh kết quả của 3 mô hình (`u_gate`, `u_df`, `u_bh`) tại thời điểm **8 ns sau mỗi cạnh lên** (18 ns, 38 ns, 58 ns, 78 ns, ...).
- **Đánh giá kết quả:** In trạng thái `OK` hoặc `MISMATCH` cho mỗi bước và đếm số lỗi.

### 3.2. Bảng kết quả mô phỏng (Slide 17)
```
#   time | inputs  | gate / dataflow / behavioral | check
#  18 ns | s=0 d=0 | q_gate=0 q_df=0 q_bh=0 |       OK
#  38 ns | s=0 d=1 | q_gate=1 q_df=1 q_bh=1 |       OK
#  58 ns | s=0 d=0 | q_gate=0 q_df=0 q_bh=0 |       OK
#  78 ns | s=1 d=0 | q_gate=1 q_df=1 q_bh=1 |       OK
#  98 ns | s=0 d=0 | q_gate=0 q_df=0 q_bh=0 |       OK
# 118 ns | s=0 d=1 | q_gate=1 q_df=1 q_bh=1 |       OK
# 138 ns | s=1 d=0 | q_gate=1 q_df=1 q_bh=1 |       OK
# 158 ns | s=0 d=0 | q_gate=0 q_df=0 q_bh=0 |       OK
# RESULT: 0 mismatches -> PASS
```

### 3.3. Phân tích dạng sóng (Waveform Analysis - Slide 17)
- Tại **60 ns – 70 ns**, `s = 1` trong khi `d = 0`. Ngõ ra `q` không đổi ngay mà chỉ lên `1` tại cạnh lên tiếp theo của clock (70 ns) $\rightarrow$ Chứng minh `s` là **synchronous (đồng bộ)**.
- `q_gate` trễ khoảng 2–3 ns so với `q_bh` do mô hình cổng logic có thời gian truyền thực tế (`#1` trễ cho mỗi cổng), trong khi mô hình hành vi `q_bh` cập nhật lý tưởng tức thời (zero simulation time).

---

## 4. HƯỚNG DẪN CHẠY MÔ PHỎNG TRÊN EDA PLAYGROUND (Slide 11)

1. Truy cập trang web: [edaplayground.com](https://edaplayground.com/)
2. Tại khung bên trái:
   - **Testbench + Design:** Chọn `SystemVerilog/Verilog`
   - **Tools & Simulators:** Chọn `Siemens Questa` (hoặc `Aldec Riviera-PRO` / `Icarus Verilog`)
3. Dán toàn bộ nội dung file `testbench.sv` vào khung bên trái (**testbench.sv**).
4. Dán toàn bộ nội dung file `design.sv` vào khung bên phải (**design.sv**).
5. Tích chọn ô **"Open EPWave after run"** nếu muốn xem giản đồ sóng.
6. Nhấn nút **Run** và quan sát kết quả transcript:
   - Transcript sẽ in bảng kết quả với dòng thông báo cuối cùng:  
     `# RESULT: 0 mismatches -> PASS`
