create table persons (
person_id serial primary key,
first_name varchar (50),
last_name varchar (50),
gender varchar (50),
age int,
occupation varchar(50),
region varchar(50)
);

create table emotion_types (
emotion_id serial primary key,
emotion_name varchar (50),
emotion_category varchar (50),
valence_score int
);

create table emotional_records (
record_id serial primary key,
person_id int,
emotion_id int,
intensity int,
recorded_at timestamp,
source varchar (50),
foreign key (person_id) references persons(person_id),
foreign key (emotion_id) references emotion_types(emotion_id)
);


create table emotion_context(
context_id serial primary key,
record_id int,
location varchar(50),
activity varchar(50),
social_setting varchar(50),
foreign key (record_id) references emotional_records(record_id)
);

select *from persons;
select *from emotion_types;
select *from emotional_records;
select *from emotion_context;

-- imtihon savolariga javoblar 
-- 1
select first_name,last_name,occupation from persons 
where region='Tashkent';

-- 2
select *from emotional_records where intensity>7;

-- 3
select distinct emotion_category from emotion_types;

-- 4
select *from emotional_records where recorded_at between '2025-01-06' and '2025-01-10';


-- 5
select et.emotion_name,avg(er.intensity)
from emotion_types et
join emotional_records er on er.emotion_id= et.emotion_id
group by et.emotion_name;


-- 6
select p.first_name,p.person_id,max(er.intensity),min(er.intensity)
from persons p
join emotional_records er on er.person_id=p.person_id
group by p.first_name,p.person_id;

-- 7
select emotion_category,count(*) 
from emotion_types 
group by emotion_category;


-- 8
select record_id,intensity,recorded_at,source from emotional_records
where intensity>(select avg(intensity) from emotional_records);


-- 9
select p.first_name,et.emotion_name,er.intensity,er.recorded_at
from persons p
join emotional_records er on er.person_id=p.person_id
join emotion_types et on et.emotion_id=er.emotion_id;


-- 10
select p.*
from persons p
left join emotional_records er on er.person_id=p.person_id;


-- 11
select ec.social_setting,er.intensity
from emotion_context ec
join emotional_records er on er.record_id=ec.record_id
where er.intensity>(select avg(intensity) from emotional_records);


-- 12
select et.emotion_id,et.emotion_name,et.emotion_category
from emotion_types et
left join emotional_records er on er.emotion_id = et.emotion_id
where er.record_id is null;


-- 13
select p.person_id,p.first_name,p.last_name,
avg(er.intensity) as person_avg_intensity
from persons p
join emotional_records er on er.person_id = p.person_id
group by p.person_id, p.first_name, p.last_name
having avg(er.intensity) > (select avg(intensity)from emotional_records);


-- 14
select p.*
from persons p
join emotional_records er on er.person_id=p.person_id
join emotion_types et on et.emotion_id=er.emotion_id
where et.emotion_name='Stress' or et.emotion_name='Burnout';


-- 15
select person_id from persons
intersect 
select person_id from emotional_records;

-- 16
select p.first_name,p.person_id,er.intensity
from persons p
join emotional_records er on er.person_id=p.person_id
order by er.intensity desc;


-- 17
select er.record_id,er.recorded_at,er.intensity,
avg(er.intensity) over (order by er.recorded_at) as running_a_i
from emotional_records er
order by er.recorded_at;

-- 18
select emotion_category,emotion_name, avg_i,
rank() over (partition by emotion_category order by avg_i desc) as emotion_r
from (select et.emotion_category,et.emotion_name,avg(er.intensity) as avg_i
from emotion_types et
join emotional_records er on er.emotion_id = et.emotion_id
group by et.emotion_category, et.emotion_name)
order by emotion_category, emotion_r;


-- 19
update emotional_records er set intensity = intensity + 1
from emotion_types et
where er.emotion_id = et.emotion_id and et.emotion_name = 'Stress';

-- 20
alter table emotional_records  modify intensity int check(intensity between 1 and 10);