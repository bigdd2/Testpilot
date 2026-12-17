-- TestPilot: Nigerian universities/faculties + phone fields. Idempotent.
alter table public.profiles add column if not exists phone text;
alter table public.profiles add column if not exists phone_verified_at timestamptz;
create unique index if not exists universities_name_unique on public.universities (lower(name));
create unique index if not exists faculties_university_name_unique on public.faculties (university_id, lower(name));
create unique index if not exists departments_faculty_name_unique on public.departments (faculty_id, lower(name));

insert into public.universities (name, short_name, country)
select v.name, v.short_name, 'Nigeria'
from (values
('University of Lagos','UNILAG'),
('University of Ibadan','UI'),
('Obafemi Awolowo University','OAU'),
('Ahmadu Bello University','ABU'),
('University of Nigeria, Nsukka','UNN'),
('University of Benin','UNIBEN'),
('University of Ilorin','UNILORIN'),
('University of Port Harcourt','UNIPORT'),
('Federal University of Technology, Akure','FUTA'),
('Federal University of Technology, Owerri','FUTO'),
('Nnamdi Azikiwe University','UNIZIK'),
('Lagos State University','LASU'),
('Olabisi Onabanjo University','OOU'),
('University of Calabar','UNICAL'),
('University of Jos','UNIJOS'),
('Bayero University Kano','BUK'),
('Usmanu Danfodiyo University','UDUS'),
('University of Maiduguri','UNIMAID'),
('Federal University of Technology, Minna','FUTMINNA'),
('Ladoke Akintola University of Technology','LAUTECH'),
('Delta State University','DELSU'),
('Ekiti State University','EKSU'),
('Adekunle Ajasin University','AAUA'),
('Kwara State University','KWASU'),
('University of Abuja','UNIABUJA'),
('Federal University of Agriculture, Abeokuta','FUNAAB'),
('Michael Okpara University of Agriculture, Umudike','MOUAU'),
('University of Uyo','UNIUYO'),
('Rivers State University','RSU'),
('Enugu State University of Science and Technology','ESUT'),
('Imo State University','IMSU'),
('Abia State University','ABSU'),
('Ebonyi State University','EBSU'),
('Osun State University','UNIOSUN'),
('Tai Solarin University of Education','TASUED'),
('Covenant University','CU'),
('Babcock University','BU'),
('Bowen University','BOWEN'),
('Afe Babalola University','ABUAD'),
('Redeemer''s University','RUN'),
('Lead City University','LCU'),
('Pan-Atlantic University','PAU'),
('American University of Nigeria','AUN'),
('Nile University of Nigeria','NILE'),
('Baze University','BAZE'),
('Landmark University','LMU'),
('Caleb University','CALEB'),
('Mountain Top University','MTU'),
('Augustine University','AUI')
) as v(name, short_name)
where not exists (select 1 from public.universities u where lower(u.name)=lower(v.name));

insert into public.faculties (university_id, name)
select u.id, f.name
from public.universities u
cross join (values
('Arts'),
('Basic Medical Sciences'),
('Clinical Sciences'),
('Dentistry'),
('Pharmacy'),
('Nursing Sciences'),
('Public Health'),
('Science'),
('Engineering'),
('Law'),
('Social Sciences'),
('Management Sciences'),
('Education'),
('Agriculture'),
('Environmental Sciences'),
('Computing')
) as f(name)
where u.country='Nigeria'
and not exists (select 1 from public.faculties x where x.university_id=u.id and lower(x.name)=lower(f.name));

select (select count(*) from public.universities where country='Nigeria') as nigerian_universities,
       (select count(*) from public.faculties) as faculties;
