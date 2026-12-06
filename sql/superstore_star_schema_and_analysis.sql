create database central_superstore 
use central_superstore
create table Customer(
Customer_key int identity(1,1) primary key, --> identity(زود كام كل مره , أبدا من كام )
Customer_id varchar(20) ,
customer_name varchar(50),
segment varchar(20)

)
create table Product (
Product_key int identity(1,1) primary key,
Product_id varchar(25),
Product_name varchar(150),
Category varchar(20),
Sub_category varchar(20)
)
create table Location (
Location_key int identity(1,1) primary key,
City varchar(20),
PostCode varchar(10) /* varchar مش رقم تعمل عليه عمليات حسابية علشان كده خليته  */ ,
Region varchar(20),
Country varchar(30),
State varchar(20)
)
create table order_date(
Date_key int identity(1,1) primary key ,
Full_date date ,
Order_Day  int ,
Order_Month int,
Order_Year int ,
Order_Quarter varchar(2)
)
create table ShipMode(
ShipMode_key int identity(1,1) primary key ,
Ship_mode varchar(20)
)
create table Sales(
Sales_key int identity(1,1) primary key ,
Order_id varchar(25),
Row_id  int ,
Sales decimal(10,2),
Quantity int,
Discount decimal(10,2),
Profit decimal(10,2),
Customer_key int,
Product_key int,
Location_key int,
ShipMode_key int,
OrderDate_key int,
ShipDate_key int 
)
alter table Sales 
add constraint Fk_Sales_Coustomer 
foreign key (Customer_Key) references Customer(Customer_key)

alter table Sales 
add constraint Fk_Sales_Product 
foreign key (Product_key) references Product(Product_key)

alter table Sales 
add constraint FK_Sales_Location 
foreign key (Location_key) references Location(Location_key)

alter table Sales 
add constraint Fk_Sales_ShipMode
foreign key (ShipMode_key) references ShipMode(ShipMode_key)

alter table Sales 
add constraint FK_Sales_OrderDate
foreign key (OrderDate_key) references order_date(Date_key)

alter table Sales 
add constraint FK_Sales_ShipDate
foreign key (ShipDate_key) references order_date(Date_key)
-- =========================================================

-- tasks-->import flat file    علشان اضيف الداتا  Wizard  استخدمت طريقة ال 
--  للداتا دي في الجدوال إلي عملناها insert  بعد كده همنعل 

----------------------------------------------------------------
--  الطريقة التانية بس أنا مش هعملها رن لأن الجدوال كدة كدة متكريتة عندي

create table import_sales(
row_id int null ,
order_id nvarchar(50) null,
order_date date null,
ship_date date null,
ship_mode nvarchar(50) null,
customer_id nvarchar(50) null,
customer_name nvarchar(50)null,
segment nvarchar(50) null,
country nvarchar(50) null,
city nvarchar(50) null,
state nvarchar(50) null,
postal_code nvarchar(50) null,
region nvarchar(50) null,
product_id nvarchar(50) null,
category nvarchar(50) null,
sub_category nvarchar(50) null,
product_name nvarchar(200) null,
sales float null,
quantity int null,
discount float null,
profit float null
)
bulk insert import_sales 
from 'path/to/data/Central_Superstore.csv' -- هيحتاج يتغير
with (
	firstrow=2, --> بقوله أبدأ من الصف التاني لان الصف الاول عبارة عن عنواين أعمدة مش بيانات 
	format ='csv', --> نوع الملف 
	fieldquote='"', --> أي نص بين علامتين تنصيص يتقرأ كجزء واحد 
	fieldterminator=',' ,--> , الفاصل بين الأعمدة هو 
	rowterminator= '\n', --> نهاية كل صف سطر جديد 
	tablock --> بيخلي العملية أسرع 
	)
-- ===========================================================
-- 1) insert Customer
	insert into Customer(Customer_id,customer_name,segment)
	select distinct Customer_id,Customer_name,segment

	from import_sales --> Wizard إسم الجدول  إلي سميته في 

	select top 10 * from Customer

--2) insert Product
	insert into product (Product_id, Product_name, Category, Sub_category)
	select Product_ID, min(Product_Name), min(Category), min(Sub_Category)
	from import_sales
	group by Product_ID
--3) 
	insert into Location (City, PostCode,Region,Country,State) --> Postal_Code import_sales أما في جدول  postalcode في الجدول اسمه  pstal code ال 
	select distinct city,Postal_Code,region,country,state --> (  الحل  Distinct     ) إحنا عاوزين المكان يتكرر مرة واحده ، بس لو عميل أشتري 3 منتجات المكان هيظهر 3 مرات 
	from import_Sales


--4)
	
	select order_date from import_Sales 
	union 
	select ship_date from import_Sales -->  عاوزين عمود واحد يكون فيه كل التواريخ ومش متكرره 
	   
insert into order_date (Full_date, Order_Day, Order_Month, Order_Year, Order_Quarter)
	   select 
			order_date As full_date,
			DAY(order_date)As Order_Day,
			month(order_date)As Order_Month,
			year(order_date)AS Order_Year,
			 CONCAT('Q', DATEPART(quarter,order_date)) As Order_Quarter --> datepart-->  بترجع الارقام من 1 لحد 4 وبتاخد اتنين النوع إلي عاوزه والتاريخ 
	   
	   from(
		   select order_date from import_Sales 
		union 
		select ship_date from import_Sales
		) as Modify_date
	select count(*) from order_date

--5)
	insert into ShipMode(Ship_mode)
	select distinct ship_mode
	from import_Sales
	select * from ShipMode

--6)
	select i.order_id , c.Customer_key
	from import_Sales i
	join Customer c 
	on i.Customer_ID=c.Customer_id -->2323

	

	

	select i.Product_ID, p.Product_key
	from import_Sales i
	join Product p
	on i.Product_ID=p.Product_id  -->2323

	select count(*)
	from import_Sales i
	join Location l	
	on i.City = l.City
	and i.Postal_Code = l.PostCode
	and i.State=l.State
	and i.Country=l.Country
	and i.Region=l.Region  -->2323

	select COUNT (*) 
	from import_Sales i 
	join ShipMode Sh 
	on i.Ship_Mode =Sh.Ship_mode
	join order_date Od 
	on i.Order_Date=Od.Full_date
	join order_date or_d
	on i.Ship_Date =or_d.Full_date -->2323
  

   insert into Sales(Order_id,Row_id,Sales,Quantity,Discount,Profit,Customer_key,Location_key,ShipMode_key,Product_key,OrderDate_key,ShipDate_key) 

	select i.Order_id,i.Row_id ,i.Sales,i.Quantity,i.Discount,i.Profit,c.Customer_key,l.Location_key,sh.ShipMode_key,p.Product_key,od.Date_key,sd.Date_key
	from import_Sales i
	join Customer c 
	on  i.Customer_ID = c.Customer_id
	join Product p 
	on i.Product_ID  = p.Product_id
	join Location l 
	on i.City = l.City
	and i.State = l.State
    and i.Postal_Code = l.PostCode
    and i.Region = l.Region
    and i.Country = l.Country
	join ShipMode sh 
	on  i.Ship_Mode = sh.Ship_mode
	join order_date od 
	on i.Order_Date = od.Full_date
	join order_date sd 
	on i.Ship_Date  = sd.Full_date

	select COUNT(*) from Sales -->2323

	select COUNT(*) from Sales
	where Customer_key is null or 
	Product_key is null or
	Location_key is null or 
	ShipMode_key is null or 
	OrderDate_key is null or 
	ShipDate_key is null --> 0 No null  

	select
    (select sum(Sales)  from import_Sales) as before_sales,
    (select sum(Sales)  from Sales)        as after_sales,
    (select sum(Profit) from import_Sales) as before_profit,
    (select sum(Profit) from Sales)        as after_profit
	 --> كلهم زي بعض بعتبر فرق بسيط أرقام عشريه 
---------------------------------------------
--1)
-- إجمالي المبيعات والربح والكمية وعدد الأوردرات 
select SUM(sales ) as Total_sales,
SUM(profit) as total_Profit,
SUM(quantity) as Total_Qantity,
count(distinct order_id)  as tota_orders
from Sales 
---------------------------------------------
--2)             الربح الإجمالي 
 select SUM (sales) as Total_sales , 
 SUM(profit) as Total_profit ,
 sum(Profit) *100 / sum(Sales) as Profit_margin_percentage
 from sales
  
  --------------------------------------------
  --3)  Category المبيعات والربح والكمية لكل  
  select  p.Category ,
  SUM(s.sales) as Total_sales ,
  SUM(s.profit) as Total_Profit , 
  SUM(s.Quantity) as Total_quantity 
  from sales s
  join product p 
  on s.Product_key=p.Product_key
  group by p.Category 
  order by Total_sales 

  ----------------------------------------
  --4)    sub-Category المبيعات والربح والكمية لكل     
   select  p.Sub_category ,
   SUM(s.sales) as Total_sales ,
   SUM(s.profit) as Total_Profit , 
   SUM(s.Quantity) as Total_quantity 
  from sales s
  join product p 
  on s.Product_key=p.Product_key
  group by p.Sub_category
  order by Total_sales 
  -----------------------------------------
  --5) Region المبيعات والربح والكمية لكل
  select l.Region
  , SUM(s.sales) as Total_sales,
  SUM(s.profit) as Total_Profit , 
  SUM(s.Quantity) as Total_quantity
  from Sales s
  join Location l
  on s.Location_key=l.Location_key
  group by l.Region
  order by Total_sales desc
  -------------------------------------
  --6)    المبيعات والربح وعدد الأوردرات لكل عميل
  select c.customer_name,
  SUM(s.sales) as Tota_sales ,
  SUM(s.Profit) as Total_profit, 
  COUNT(distinct Order_id) as Total_order
  from Sales s
  join Customer c
  on s.Customer_key=c.Customer_key
  group by c.customer_name
  -------------------------------------
  --7)  المبيعات والربح وعدد الأوردرات لكل طريقة شحن
  select Ship_mode ,
  SUM(s.sales) as Tota_sales ,
  SUM(s.Profit) as Total_profit ,
  COUNT(distinct Order_id) as Total_order
  from ShipMode sh
  join Sales s
  on s.ShipMode_key =sh.ShipMode_key
  group by Ship_mode 

  --------------------------------------
  -- 8)	المبيعات والربح وعدد الأوردرات لكل سنة  
  select od.Order_Year ,
  SUM(s.sales) as Total_sales ,
  SUM(s.Profit) as Total_profit ,
  COUNT(distinct Order_id) as Total_order
  from  order_date od
  join Sales s 
  on s.OrderDate_key =od.Date_key
  group by od.Order_Year
   
   --------------------------------------
   --9) المبيعات والربح وعدد الأوردرات لكل سنة وشهر
  select od.Order_Year ,
  od.Order_Month ,
  SUM(s.sales) as Total_sales , 
  SUM(s.Profit) as Total_profit ,
  COUNT(distinct Order_id) as Total_order
  from  order_date od
  join Sales s 
  on s.OrderDate_key =od.Date_key
  group by od.Order_Year , od .order_Month 
  ----------------------------------------
  --10) State المبيعات والربح وعدد الأوردرات لكل 
   select state ,
   SUM(s.sales) as Total_sales ,
   SUM(s.Profit) as Total_profit ,
   COUNT(distinct Order_id) as Total_order
  from  Location l
  join Sales s 
  on s.Location_key =l.Location_key
  group by l.State 
  ------------------------------------------ 
  --11)  المبيعات والربح والكمية لكل منتج بمفرده
  select p.Product_name ,
  p.Category,p.Sub_category,
  SUM(s.sales) as Total_sales,
  SUM(s.Profit) as Total_profit ,
  SUM(s.Quantity) as Total_Quantity
  from sales s
  join Product p 
  on s.Product_key =p.Product_key
  group by p.Category ,p.Product_name ,p.Sub_category -->group by غالباً لازم تكون موجودة في  sum,....() أو مش داخل  Aggregate Function مش  select  لاحظ: أي عمود في 
  ---------------------------------------------- 
  --12) Category متوسط الخصم والأداء لكل
  select p.category, 
  AVG(s.Discount)Avg_Discount,
  SUM(s.sales) as Total_sales ,
  SUM(s.Profit) as Total_profit, 
  COUNT(distinct Order_id) as Total_order
  from Sales s 
  join Product p 
  on s.Product_key=p.Product_key
  group by p.Category 
  order by Avg_Discount desc
  ----------------------------------------------
  -- 13) Sub_category متوسط الخصم والأداء لكل 
  select p.Sub_category, 
  AVG(s.Discount)Avg_Discount,
  SUM(s.sales) as Total_sales ,
  SUM(s.Profit) as Total_profit,
  COUNT(distinct Order_id) as Total_order
  from Sales s 
  join Product p 
  on s.Product_key=p.Product_key
  group by p.Sub_category
  ----------------------------------------------
  -- 14) category متوسط الربح لكل أوردر، لكل
  select p.category,
  SUM(s.sales) as Total_sales ,
  SUM(s.Profit) as Total_profit,
  COUNT(distinct Order_id) as Total_order,
  SUM(s.Profit) / COUNT(distinct Order_id) as Avg_profit_per_order
  from Sales s 
  join Product p 
  on s.Product_key=p.Product_key
  group by p.Category  
 
 -------------------------------------------------
 -- 15) أعلى 10 منتجات حسب إجمالي المبيعات
 select top 10  p.Product_name,
 p.Category, 
 SUM(s.sales) as Total_sales ,
 SUM(s.Profit) as Total_profit ,
 SUM(s.quantity) as Total_Quantity
 from Product p
  join Sales s
  on s.Product_key = p.Product_key
  group by p.Product_name ,p.Category
  order by Total_sales desc
  -------------------------------------------------
  --16)  أعلى 10 عملاء حسب إجمالي الربح
	 select top 10 c.Customer_name,
	 SUM(s.Sales) AS Total_Sales,
	 SUM(s.Profit) AS Total_Profit, 
	 COUNT(distinct s.Order_id) AS Total_Orders
	from Customer c
	JOIN Sales s
	on s.Customer_key = c.Customer_key
	group by c.Customer_name
	order by Total_Profit desc
   --------------------------------------------------
   --17) أعلى 10 عملاء حسب عدد الأوردرات
   select top 10 c.customer_name ,
   SUM(s.sales) as Total_sales ,
   SUM(s.Profit) as Total_profit ,
   COUNT(distinct Order_id) as Total_orders
   from Customer c
   join Sales s
   on s.Customer_key =c.Customer_key
   group by c.customer_name
   order by Total_orders desc 
   --------------------------------------------
   --18) أعلى 10 عملاء حسب إجمالي المبيعات
    select top 10 c.customer_name ,
	SUM(s.sales) as Total_sales ,
	SUM(s.Profit) as Total_profit ,
	COUNT(distinct Order_id) as Total_orders
   from Customer c
   join Sales s
   on s.Customer_key =c.Customer_key
   group by c.customer_name
   order by Total_sales desc 
     ----------------------------------------------
  --19) إجمالي الربح سالب
  select p.Product_name ,
  p.Category,SUM(s.sales) as Total_sales ,
  SUM(s.Profit) as Total_profit
  from Product p
  join Sales s
  on p.Product_key =s.Product_key
  group by p.Category,p.Product_name
  having SUM(s.Profit) < 0
  ---------------------------------------------

  -- 20) إجمالي الربح موجب
   select p.Product_name ,
   p.Category,SUM(s.sales) as Total_sales ,
   SUM(s.Profit) as Total_profit
  from Product p
  join Sales s
  on p.Product_key =s.Product_key
  group by p.Category,p.Product_name
  having SUM(s.Profit) > 0 
  -----------------------------------------
  -- 21) تكرار الشراء لكل عميل  
  select c.customer_name , 
  COUNT (distinct s.Order_id) as Count_Distinct_order ,
  SUM(s.sales) as Total_sales
  from Customer c
  join Sales s
  on s.Customer_key =c.Customer_key
  group by c.customer_name
  order by Count_Distinct_order desc
  --------------------------------------
   -- 22)  Segment متوسط قيمة الأوردر لكل
   select c.segment ,
   COUNT(distinct s.order_id) as Total_orders ,
   ( SUM(s.sales) / COUNT (distinct s.Order_id)) as Avg_value_order
   from Sales s
   join Customer c
   on s.Customer_key=c.Customer_key
   group by c.segment
    
	---------------------------------------------
	--23) Segment المبيعات والربح لكل 
   select c.segment , 
   SUM(s.sales) as Total_sales,
   SUM(s.Profit)as Total_profit,
   COUNT(distinct s.order_id) as Total_orders  
   from Sales s
   join Customer c
   on s.Customer_key=c.Customer_key
   group by c.segment
   order by Total_profit desc
   ---------------------------------------------- 
   --24) متوسط أيام الشحن لكل طريقة شحن
   -- datediff--> (unit , start_date , end_date ) <--بتأخد  datediff في حاجة أسمها  
   select sh.Ship_mode , 
   AVG (datediff(day,od.Full_date,sh_d.full_date)) as Avg_days
   from Sales s
   join ShipMode sh
   on s.ShipMode_key=sh.ShipMode_key
   join order_date od 
   on s.OrderDate_key=od.Date_key 
   join order_date sh_d 
   on s.ShipDate_key= sh_d. Date_key
   group by sh.Ship_mode 


   -----------------------------------
   -- **********************************************************
	--					CTE	بعض
   -- **********************************************************
   -- 1):CTE

   with classification_Dis as (
   select Sales,profit, 
   case 
		when discount >.5  then 'large_Discount'
		else 'normal'
	end as Discount_level
	from Sales 
)
select Discount_level,
sum(Sales) as Total_sales,
Sum(profit) as Total_profit ,
count(*) as Count_
from classification_Dis 
group by  Discount_level





--------------------------------------------------------------

-- 2):CTE
-- أعلي 10 عملاء ربحًا
With Cus_Profit as (
select c.customer_name ,
SUM(s.Profit) as Total_profit
from Sales s
join Customer c 
on c.Customer_key=s.Customer_key
group by c.customer_name
) 
select top 10 *
from cus_profit
order by total_profit desc

--------------------------------------------------
--3): CTE

-- عملاء اشتروا أكتر من المتوسط العام
with cus_total as (
select c.customer_name ,
SUM(s.sales) as total_Sales
from Sales s
join Customer c 
on s.Customer_key =c.Customer_key
group by c.customer_name 
)
select * 
from cus_total 
where total_Sales > (select AVG(total_Sales)  from cus_total)  /* Where مع sub_query */ 
order by total_Sales desc 

-------------------------------------------------------- 
-- Sub_category نفس فكرة إلي فوق بس مع  
-- أقل ربح من المتوسط
-- 4) CTE  
With Sub_cat_Profit as (
select p.Sub_category,
SUM( s.profit) as Total_profit 
 from sales s
 join product p
 on s.Product_key = p.Product_key 
 group by p.Sub_category 
 ) 
 select * 
 from Sub_cat_Profit 
 where Total_profit <( select AVG(total_profit) from Sub_cat_Profit)
 order by Total_profit

 ----------------------------------------------------------

 -- ******************************************************
 --                         View
 -- ******************************************************
 -- 1)    
 create view Category_preformance as 
 select p.category , 
 sum(s.sales) as Total_sales,
 sum(s.profit) as Total_Profit,
 sum(s.Quantity) as Total_quantity
from Sales s
join Product p
on s.Product_key =p.Product_key
group by Category 

select * from Category_preformance
order by Total_sales desc
------------------------------------------------------------
--2) 
create view customer_preformance as 
select c.customer_name,
c.segment , SUM(s.Sales) as Total_sales ,
SUM(profit) as Total_profit, 
COUNT(distinct Order_id )as total_orders
from Sales s
join Customer c 
on s.Customer_key =c.Customer_key
group by c.customer_name,c.segment

select *from customer_preformance 
-------------------------------------------------------------
--3) 
create view month_performance as 
select od.Order_Month,
od.Order_Year ,
SUM(s.sales) as Total_sales ,
SUM(s.profit) as Total_profit ,
COUNT(distinct Order_id) as total_orders,
SUM(s.sales)/COUNT(distinct Order_id) as Avg_order_val
from sales s
join order_date od
on s.OrderDate_key = od.Date_key
group by od.Order_Month,od.Order_Year




/************************************************************************************************/

-- 1                                          procedure 
create procedure get_reg
@regionName varchar(50)
as 
begin 
	select l.Region, 
	SUM(s.sales) as Total_sales , 
	SUM(s.profit) as Total_profit, 
	COUNT(distinct s.Order_id) as toatal_order
	from sales s 
	join Location l
	on s.Location_key = l.Location_key
	where l.Region =@regionName
	group by l.Region
end  


exec get_reg  @RegionName = 'Central'


------------------------------------------------
--2)                                 procedure

create procedure category_by_year 
@cat_name varchar(50),
@year int 
as 
begin 
	select p.Category,
	od.Order_Year,
	SUM(s.sales) as Total_sales,
	SUM(s.profit) as Total_profit ,
	COUNT(distinct s.Order_id) as  Total_orders
	from Sales s
	join Product p 
	on s.Product_key =p.Product_key
	join order_date od 
	on s.OrderDate_key =od.Date_key
	where p.Category =@cat_name
	and od.Order_Year =@year
	group by p.Category,od.Order_Year
end

exec  category_by_year @cat_name ='Technology',@year =2014
exec  category_by_year @cat_name ='Technology',@year =2015


------------------------------------
-- علشان اربطهم ببايثون وأطلع منهم شوية رسومات  Query شوية 
--"Pyodbc" المكتية إلي هربط بيها في بايثون إسمها 
--(..... في حاجات منهم يمكن أكون كتبتهم قبل كدة بس (التكرارر يعلم 
--1) KPi ملخص سريع لأهم ال 
 Select SUM(sales) as Total_sales ,
 SUM(profit) as Total_profit,
 SUM(quantity) as Total_quantity,
 COUNT(distinct Order_id) as Total_order,
 SUM(profit) *100 /SUM(sales) as profit_margian
 from sales

 ----------------------------------------
 --2) Category المبيعات والربح حسب 
 select p.Category,
 SUM(sales) as Total_sales,
 SUM(profit) as Total_Profit
  from Sales s
 join Product p 
 on s.Product_key =p.Product_key
 group by p.Category

 --------------------------------------------------
 --3) Sub-category المبيعات والربح وهامش الربح حسب
 select p.Sub_category,
 SUM(sales) as Total_sales,
 SUM(profit) as Total_Profit,
 SUM(s.profit) *100 /SUM(s.sales) as profit_Margin
 from Sales s 
 join Product p
 on s.Product_key = p.Product_key
 group by p.Sub_category
 order by Total_sales desc
 -------------------------------------------------
 --4)أعلى 10 منتجات مبيعا 
 select top 10 p.Product_name,
 SUM(sales) as Total_sales,
 SUM(s.profit) as total_profit,
 SUM(s.profit) *100 /SUM(s.sales) as profit_Margin
 from Sales s
 join Product p
 on s.Product_key=p.Product_key
 group by p.Product_name
 order by Total_sales desc
 ---------------------------------------------------- 
 --5)Segment المبيعات والربح وعدد الطلبات حسب
 select c.segment,
 SUM(sales) as Total_sales,
 SUM(profit) as Total_Profit,
 count(distinct s.order_id) as Total_orders,
 SUM(s.profit) *100 /SUM(s.sales) as profit_Margin
 from Sales s
 join Customer c
 on s.Customer_key =c.Customer_key
 group by c.segment
 -------------------------------------------------------------
 --6) أعلي 10 عملاء من حيث المبيعات 
 select top 10 c.customer_name,
 SUM(s.sales) as total_sales,
 sum(s.profit) as Total_Profit,
 SUM(s.profit) *100 /SUM(s.sales) as profit_Margin
 from Sales s
 join Customer c
 on s.Customer_key = c.Customer_key
 group by c.customer_name
 order by total_sales desc

 ----------------------------------------------------------------------
 --7) المبيعات والربح حسب طريقة الشحن
 select sh.Ship_mode,
 count(distinct s.order_id) as Total_Orders,
 sum(s.sales) as Total_Sales,
 sum(s.profit) as Total_Profit,
 SUM(s.profit) *100 /SUM(s.sales) as profit_Margin
 from Sales s
 join ShipMode sh 
 on s.ShipMode_key = sh.ShipMode_key
 group by sh.Ship_mode

 ------------------------------------------------------
 -- 8) المبيعات والربح لكل سنة
select od.Order_Year,
 sum(s.sales) as Total_Sales,
 sum(s.profit) as Total_Profit,
 sum(s.profit) *100 /sum(s.sales) as profit_Margin
from Sales s
join order_date od 
on s.OrderDate_key = od.Date_key
group by od.Order_Year
order by od.Order_Year
----------------------------------------------------------
--9) المبيعات و الربح شهريا عبر كل السنين
select od.Order_Year,
 od.Order_Month,
 sum(s.sales) as Total_Sales,
 sum(s.profit) as total_profit
 from Sales s
 join order_date od
 on s.OrderDate_key = od.Date_key
 group by od.Order_Year, od.Order_Month
 order by od.Order_Year, od.Order_Month 

 --------------------------------------------------
 -- 10) المبيعات و الربح حسب الربع لكل سنة
 select od.Order_Year,
 od.Order_Quarter,
 sum(s.sales) as Total_Sales,
 sum(s.profit) as Total_Profit,
 sum(s.profit) *100 /sum(s.sales) as profit_Margin
 from Sales s
 join order_date od on s.OrderDate_key = od.Date_key
 group by od.Order_Year, od.Order_Quarter
 order by od.Order_Year, od.Order_Quarter

 ----------------------------------------------------
 -- 11) Region المبيعات والربح حسب 
 select l.Region, 
 sum(s.sales) as Total_Sales,
 sum(s.profit) as Total_Profit
from Sales s
join Location l on s.Location_key = l.Location_key
group by l.Region --> بس مش الدنيا Centerl  كلها 

----------------------------------------------------------
 --12)State المبيعات حسب 
 select l.State,
 sum(s.sales) as Total_Sales,
 sum(s.profit) as Total_Profit,
 sum(s.profit) *100 /sum(s.sales) as profit_Margin
 from Sales s
 join Location l on s.Location_key = l.Location_key
 group by l.State
 order by Total_Sales desc
 -----------------------------------------------------
 --13)  العلاقة بين مستوى الخصم والمبيعات والربح
 select 
 case 
		When s.Discount =0 then 'NoDiscount'
		when s.Discount <=.2  then 'Low'
		when s.Discount<=.4  then 'Meduim'
		else 'High'
  end as Discount_value,
  count (*) as count_tran,
  SUM(s.sales) as Total_sales,
  sum(s.profit) as Total_profit,
  sum(s.profit) *100 /sum(s.sales) as profit_Margin
from Sales s
group by  case 
		When s.Discount =0 then 'NoDiscount'
		when s.Discount <=.2  then 'Low'
		when s.Discount<=.4  then 'Meduim'
		else 'High'
  end

