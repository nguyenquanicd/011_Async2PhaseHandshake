# AHS2 simulation and verification workspace

This workspace sits under `verification/sim/` beside the active RTL and legacy environment. The approved testbench architecture, requirements and gate status are in [the design verification specification](docs/00_plan/dv_spec.md) and [the decision record](docs/00_plan/signoff.md).

Workspace mô phỏng nằm tại `verification/sim/`, cùng dự án với RTL và testbench cũ. Xem [đặc tả kiểm chứng](docs/00_plan/dv_spec.md) và [biên bản phê duyệt](docs/00_plan/signoff.md) để biết phạm vi, yêu cầu và trạng thái các cổng phê duyệt.

## Setup and replay / Thiết lập và tái chạy

Use Python 3.12, Verilator with its installed runtime headers and a compatible C++20 compiler. The qualification runner compiles natively, without depending on GNU Make or a POSIX shell on Windows. From this directory:

Dùng Python 3.12, Verilator kèm thư viện runtime và trình biên dịch C++20 tương thích. Chạy lệnh từ thư mục này. Trên Windows, script biên dịch trực tiếp, không cần GNU Make hoặc shell POSIX.

```powershell
python scripts/qualify.py --verilator verilator_bin --cxx g++
python scripts/probe_depth.py --verilator verilator_bin --cxx g++
```

If the executables are outside `PATH`, supply their paths as arguments. Set `--verilator-root` only when the header installation is outside the usual location next to the tools. For the depth probe, `--common` points to the workspace's `000_Common` library when it lives elsewhere.

Nếu công cụ không nằm trong `PATH`, truyền đường dẫn vào đối số tương ứng. Dùng `--verilator-root` nếu thư viện runtime nằm ngoài vị trí mặc định của bộ công cụ. Dùng `--common` nếu thư viện `000_Common` nằm ở vị trí khác.

Qualification replays one known-good vector and nine known-bad cases at seed 1. It succeeds when the good vector finishes and each negative case produces its own expected checker failure. The depth probe checks that the installed option-1 dependency has the 2 stages of REQ-CLK-003 and HDS DEC-013. Its nonzero result flags an incorrect stage count or a tool failure. The receipt distinguishes those cases.

Phép tự kiểm chạy một bộ kích thích đúng và chín tình huống lỗi ở seed 1. Phép thử đạt khi bộ đúng chạy xong và mỗi trường hợp lỗi bị bộ kiểm tra tương ứng phát hiện. Phép đo độ sâu kiểm tra lựa chọn 1 của thư viện có đúng 2 tầng theo REQ-CLK-003 và HDS DEC-013. Biên bản chạy phân biệt lỗi số tầng và lỗi công cụ.

## Evidence and limits / Bằng chứng và giới hạn

Each invocation creates a new `runs/` directory with frozen sources, exact commands, tool output, a resource record and file hashes. Keep failed attempts for triage. The checker self-test uses discrete vector calls without a DUT waveform. The depth probe dumps only a bounded library-instance trace. The simulation-led block campaign remains subject to G3 approval and later coverage review.

Mỗi lần gọi script tạo một thư mục mới trong `runs/` gồm mã nguồn cố định, lệnh, nhật ký, dữ liệu tài nguyên và mã băm. Giữ lại các lần chạy lỗi để phân tích. Tự kiểm bộ kiểm tra không dùng DUT nên không tạo waveform. Phép đo độ sâu chỉ ghi waveform giới hạn của phần tử thư viện. Chiến dịch kiểm chứng khối cần G3 và bước xét duyệt độ phủ sau khi đo.
