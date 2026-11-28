# BSS v12 Defense Arena (Bài tập thực hành Anti-Cheat trong Roblox Studio)

Bộ lab hoàn chỉnh để bạn bỏ script tấn công vào và tự viết code phòng thủ phía Server, có bảng điểm **BREACH ❌ / BLOCKED 🛡️** trực tiếp trên màn hình.

## Cấu trúc 3 file

1. `1_ArenaWorld_And_Remotes.server.luau` → Dán vào **`ServerScriptService`** (Script thường).
   - Tự dựng 17 bãi hoa (`Workspace.FlowerZones`), tường test Noclip (`AntiNoclipTestWall`), 6 tổ ong (`Workspace.Honeycombs`), pháo & boosters (`Workspace.Toys`), `Collectibles` tự spawn token, `Monsters`, `NPCs`, `CoreStats`, và đầy đủ `ReplicatedStorage.Events` khớp 100% với `bss_anticheat_reference_v12.luau`.
2. `2_YourDefense_Exercise.server.luau` → Dán vào **`ServerScriptService`** (Script thường).
   - File bài tập của bạn. Mặc định `ENABLE_REFERENCE_SOLUTION = false` (chỉ ghi nhận `BREACH ❌` chứ chưa chặn) để bạn tự viết code vào 3 vùng `TODO`:
     - `TODO 1`: Chặn `RemoteFuzzer` (`NaN`, `Inf`, chuỗi dài), Rate Limit spam, `FastDig` cooldown, và kiểm tra khoảng cách `ClaimHive` / `ToyEvent`.
     - `TODO 2`: Chặn nhặt `Token` từ xa (`> 14 studs`).
     - `TODO 3`: Chặn `CFrameStep` (tốc độ ngang `> 34`), `Noclip` (Raycast xuyên tường), `Parabolic Glider / Fly` (`airTime > 2.8s`) và rollback `hrp.CFrame`.
   - Khi muốn kiểm tra đáp án mẫu chặn full v12, đổi `ENABLE_REFERENCE_SOLUTION = true`.
3. `3_Studio_v12_Attacker.client.luau` → Dán vào **`StarterPlayer -> StarterPlayerScripts`** (`LocalScript`).
   - Mô phỏng các đòn tấn công của `bss_anticheat_reference_v12.luau` chạy trực tiếp trong Roblox Studio Play Solo (không cần executor ngoài, không bị lỗi `HttpGet`/`loadstring`), kèm nút `▶ CHẠY FULL SUITE V12`.
   - Nếu bạn chạy trong môi trường có hỗ trợ `loadstring` + `HttpGet`, bạn cũng có thể chạy thẳng `bss_anticheat_reference_v12.luau` vì toàn bộ `Workspace` & `Events` của map đã khớp sẵn.
