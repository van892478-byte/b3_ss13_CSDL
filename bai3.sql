-- tạo bảng log
create table Price_Changes_Log (
	LogID int primary key auto_increment,
    MedicineID int,
    OldPrice decimal(10,2),
    NewPrice decimal(10,2),
    StatusChange varchar(20),
    DifferenceAmount decimal(10,2)
);
-- tạo trigger

delimiter //

create trigger CheckMedicinePrice
before update
on Medicines
for each row
begin

	-- chặn giá <= 0
	if NEW.price <= 0 then
		signal sqlstate '45000'
        set message_text = 'Loi: Gia thuoc moi khong hop le';
	end if;

	-- tăng giá
	if NEW.price > OLD.price then
    
		insert into Price_Changes_Log(
			MedicineID,
            OldPrice,
            NewPrice,
            StatusChange,
            DifferenceAmount
        )
        values(
			OLD.medicine_id,
            OLD.price,
            NEW.price,
            'TANG GIA',
            NEW.price - OLD.price
        );
        
	end if;

	-- giảm giá
	if NEW.price < OLD.price then
    
		insert into Price_Changes_Log(
			MedicineID,
            OldPrice,
            NewPrice,
            StatusChange,
            DifferenceAmount
        )
        values(
			OLD.medicine_id,
            OLD.price,
            NEW.price,
            'GIAM GIA',
            OLD.price - NEW.price
        );
        
	end if;

end //

delimiter ;
-- test tăng giá

update Medicines
set price = 120000
where medicine_id = 1;
-- test giảm giá
update Medicines
set price = 90000
where medicine_id = 1;
-- test cập nhật tồn kho
update Medicines
set stock = 50
where medicine_id = 1;

-- test giá âm
update Medicines
set price = -5000
where medicine_id = 1;
-- xem log
select * from Price_Changes_Log;