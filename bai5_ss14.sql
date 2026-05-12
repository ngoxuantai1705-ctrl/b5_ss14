create database ss14_b5;
use ss14_b5;

use rikkeiclinicdb;

-- triển khai procedure

drop procedure if exists payhospitalfee;

delimiter //

create procedure payhospitalfee(
    in p_patient_id int,
    in p_amount decimal(18,2),
    out p_message varchar(255)
)
begin

    declare v_balance decimal(18,2);

    -- bắt lỗi sql
    declare exit handler for sqlexception
    begin
        rollback;

        set p_message = 'loi he thong - giao dich da rollback';
    end;

    -- khởi tạo transaction
    start transaction;

    -- kiểm tra số tiền hợp lệ
    if p_amount <= 0 then

        rollback;

        set p_message = 'loi: so tien thanh toan phai lon hon 0';

    else

        -- lấy số dư ví
        select balance
        into v_balance
        from wallets
        where patient_id = p_patient_id;

        -- kiểm tra số dư ví
        if v_balance < p_amount then

            rollback;

            set p_message = 'loi: so du vi khong du';

        else

            -- trừ tiền trong ví
            update wallets
            set balance = balance - p_amount
            where patient_id = p_patient_id;

            -- giảm công nợ
            update patient_invoices
            set total_due = total_due - p_amount
            where patient_id = p_patient_id;

            -- xác nhận transaction
            commit;

            set p_message = 'thanh toan thanh cong';

        end if;

    end if;

end //

delimiter ;


-- nghiệm thu

-- trường hợp 1
-- giao dịch hợp lệ

call payhospitalfee(
    1,
    100000,
    @message
);

select @message;

select *
from wallets
where patient_id = 1;

select *
from patient_invoices
where patient_id = 1;


-- trường hợp 2
-- số dư ví không đủ

call payhospitalfee(
    2,
    200000,
    @message
);

select @message;

select *
from wallets
where patient_id = 2;


-- trường hợp 3
-- truyền số âm

call payhospitalfee(
    1,
    -50000,
    @message
);

select @message;