create database rikkeiclinicdb;
use rikkeiclinicdb;
-- xác định tham số
-- input :
-- p_total_cost: tổng chi phí ban đầu
-- p_patient_type: diện bệnh nhân
-- output :
-- p_final_amount: số tiền cuối cùng phải thu
-- p_message: thông báo trạng thái
-- vì procedure vừa nhận dữ liệu vừa trả kết quả
-- nên dùng:
-- in: nhận dữ liệu từ người dùng
-- out: trả dữ liệu ra ngoài
-- phần 2: tạo procedure
delimiter //
create procedure calculatehospitalbill(
    in p_total_cost decimal(18,2),
    in p_patient_type varchar(20),
    out p_final_amount decimal(18,2),
    out p_message varchar(100)
)
begin
    -- nếu tổng chi phí âm
    -- hệ thống phải chặn và trả lỗi
    if p_total_cost < 0 then
        set p_final_amount = 0;
        set p_message = 'loi: chi phi khong hop le';
    else
        -- bệnh nhân bhyt chỉ đóng 20%
        if p_patient_type = 'bhyt' then
            set p_final_amount = p_total_cost * 0.2;
        -- bệnh nhân vip giảm 10%
        elseif p_patient_type = 'vip' then
            set p_final_amount = p_total_cost * 0.9;
        -- bệnh nhân thường đóng toàn bộ
        elseif p_patient_type = 'thuong' then
            set p_final_amount = p_total_cost;
        -- nếu nhập sai diện bệnh nhân
        else
            set p_final_amount = 0;
            set p_message = 'loi: dien benh nhan khong hop le';
        end if;
        -- chỉ gán thông báo thành công
        -- khi dữ liệu hợp lệ
        if p_final_amount > 0 then
            set p_message = 'da tinh toan xong';
        end if;
    end if;
end //
delimiter ;
-- phần 3 : kiểm thử
-- test bhyt
call calculatehospitalbill(
    1000000,
    'bhyt',
    @final_amount,
    @message
);
select @final_amount,@message;
-- kết quả:
-- bệnh nhân chỉ đóng 20%
-- 1000000 -> 200000
-- test vip
call calculatehospitalbill(
    1000000,
    'vip',
    @final_amount,
    @message
);
select @final_amount,@message;
-- kết quả:
-- giảm 10%
-- 1000000 -> 900000
-- test thuong
call calculatehospitalbill(
    1000000,
    'thuong',
    @final_amount,
    @message
);
select @final_amount,@message;
-- kết quả:
-- đóng toàn bộ
-- 1000000 -> 1000000
-- test lỗi chi phí âm
call calculatehospitalbill(
    -500000,
    'vip',
    @final_amount,
    @message
);
select @final_amount,@message;
-- kết quả:
-- final_amount = 0
-- message = loi: chi phi khong hop le