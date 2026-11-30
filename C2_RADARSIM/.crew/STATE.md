# Trạng thái tác vụ
**Mục tiêu:** hợp nhất D:\C2_Skeleton\{RadarSim,C2} (chỉ đọc) thành C2_RADARSIM: nhiều RadarSim <-> 1 C2Center; kèm tài liệu pipeline/MFC/UDP.
**Đặc tả:** docs\SPEC.md (ổn định, §8 đồng bộ giờ + CLI-15 IClock).
**Test nghiệm thu:** src\LinkTests (140), src\ProbeCenter (B2), build\b4_radars.ps1 (B4).
**Lựa chọn người dùng:** CAT-061/062/063 của repo C2; 100% UDP (TCP chỉ giải thích); build v140; giờ radar trong I062/070 + C2 ước lượng lệch; run_in_one.bat cho 1 máy.
**Kiến trúc:** AsterixLib (giữ) <- LinkLib (PurServer/C2Client/C2Hub/TrackTable/History/ClockSync/Merge, không MFC) <- RadarSim (MFC), C2Center (MFC), LinkTests/ProbeCenter. C2Test/TestScr giữ đối chứng.

## Đã xong (30/11)
- **B1:** ResetStats khi LoadIni (hết lẫn Stats), AddRadar không chặn Stop (<500 ms), SPEC CLI-15 + ghi chú IClock. LinkTests 140/140 Debug+Release; nghiệm thu độc lập 140/140.
- **B2:** RadarSim dùng PurServer+TrackStore; bỏ CSession/CC_Listen/Asterix/Control; time128 lúc tính vị trí; SeedTracks; DlgLinks/Sess/Block mới. 3 lần PASS; sau rebuild cuối: STREAMING 106 ms, PEAK 4, RX062 12, DEL 8966 ms (final_b2.txt); trước đó 108/110/111 ms.
- **B3:** C2Center trong sln (9 project), 1000x480 DLU, radar list/track/PPI double-buffer/log/status.txt; **sửa lỗi thứ tự radar list** (InsertItem(0) làm đảo -> dùng GetItemCount) và chọn sẵn dòng 0. Build 0/0.
- **B4:** build toàn sln Debug+Release 0 Warning/0 Error (final_*.log); LinkTests 140/140 x2 trước và x2 sau rebuild cuối (final_linktests_*.txt: 73.5 s/72.7 s); AsterixTests 0 lỗi; 3 RadarSim (8000/8100/8200, SIC 11/12/13, scale 20) + C2Center: 3 link state=3, track 3+3+0 (radar 3 tự DEL), offset 0/+5000/−3000, q=2, 254 gói, tắt/bật radar 1 + đóng WM_CLOSE đạt (b4_radars.txt, b4_c2center.png, b4_toggle_off.png). C2Center<->TestScr gốc: state=3, 3 track (b4_testscr.png). dumpbin: không phụ thuộc MSVCP/VCRUNTIME/MFC DLL (chỉ DLL hệ thống). Ảnh RadarSim 1205x678, bảng track 4 dòng (b4_radarsim.png; hex 994x518). Đã sửa race build song song: thêm ProjectReference LinkLib/AsterixLib vào RadarSim.vcxproj; rebuild -t:Rebuild -m Debug+Release 0/0, không còn LNK1104 (final_parallel_*.log).
- **run_in_one.bat:** 118 dòng, 1 radar -> 4 track; 3 radar -> 12 track, cả 3 STREAMING (b4_run_in_one*.txt). Đã thay timeout -> ping cho Git Bash.
- **B5:** docs\HUONG_DAN.md 1.219 dòng, đủ 9 mục + 9.3 CHƯA KIỂM + 9.4 số đo B4.
- **B6:** đã thêm dòng C2_RADARSIM vào bảng project D:\ClaudeCode\CLAUDE.md.

## Chưa kiểm / nợ
- **RadarSim <-> C2Test gốc:** CHƯA kiểm. Đã thử automation WM_COMMAND/WM_SETTEXT/IPM_SETADDRESS; ô nhập của C2Test cũ không nhận lệnh cross-process (C2Center<->TestScr thì đạt). Cần thao tác tay; đã ghi trong HUONG_DAN 9.3 mục 5.
- Nhiều máy thật, tường lửa UDP, tải nặng (300 track x 3 radar), mở sln bằng IDE VS2015: chưa kiểm (9.3).
- build\b4_accept.sh chưa chạy end-to-end (các thành phần đã chạy riêng và đạt).
- hub_tol.ini ở gốc chưa dùng/không rõ nguồn.
- src\RadarSim\Common\Test_Core.cpp cũ (không nằm trong vcxproj) còn tham chiếu Asterix.h/Control.h đã xóa — nợ dọn, không ảnh hưởng build.
- Build song song trước đây có thể LNK1104 do thiếu ProjectReference trong RadarSim.vcxproj — đã sửa; nếu tái hiện, dùng -m:1 và báo lại.
- Nguyên nhân lượt B2 đầu chỉ thấy 3 record: build sln song song ghi đè bin khi exe đang chạy; store=4 và block CAT-062 có đủ 4 record khi chạy tách. Không phải lỗi code.

## Việc nền / quyền
- Đã dừng 7 MSBuild + 5 LinkTests treo của lượt test nền (taskkill, xác nhận sạch, 30/11 19:36). Không còn agent chạy nền. Người dùng cho phép thao tác tự do trong project; vẫn hỏi mục 6 HANDOVER.
- Số lần hỏi người dùng: 1/3. Leo thang model: không (workhorse-2 free cho B3 theo yêu cầu).
**Thiết kế:** .crew\B2_RADARSIM_DESIGN.md, B3_C2CENTER_DESIGN.md, B4_ACCEPTANCE_PLAN.md; bằng chứng build\logs\.
