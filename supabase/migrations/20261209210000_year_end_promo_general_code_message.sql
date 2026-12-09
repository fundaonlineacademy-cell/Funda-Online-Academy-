-- Keep influencer-code validation aligned with the current general Year-End promotion code.
create or replace function course_promotion_private.check_promoter(p_code text) returns void
language plpgsql security definer set search_path to ''
as $function$
declare
 v_uid uuid:=course_checkout_private.student_uid();
 v_email text;
 v_promoter uuid;
begin
 select p.id,p.email into v_promoter,v_email
 from course_promotion_private.codes c
 join course_promotion_private.promoters p on p.id=c.promoter_id
 where c.code=p_code;

 if v_promoter is null then return; end if;

 if exists(select 1 from auth.users u where u.id=v_uid and lower(u.email)=v_email) then
  raise exception 'You cannot use your own influencer code. Use FUNDA40 for the general promotion.';
 end if;

 if exists(
  select 1
  from public.ambassador_v2_referrals r
  join public.ambassador_programme_applications a on a.id=r.application_id
  where r.student_user_id=v_uid and lower(a.email) is distinct from v_email
 ) then
  raise exception 'Your account is already linked to another ambassador. Use FUNDA40 for the same student discount.';
 end if;
end
$function$;
