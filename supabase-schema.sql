-- اجرا در Supabase SQL Editor (یک بار)
-- پنل مدیر با کد دسترسی باز می‌شود. کد در سمت سرور بررسی می‌شود، نه در مرورگر.
-- برای تغییر کد، عدد '84' را عوض کنید و دوباره اجرا کنید.
create or replace function public.admin_list_submissions(p_code text)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_code is distinct from '84' then
    raise exception 'invalid_code';
  end if;
  return coalesce((
    select jsonb_agg(jsonb_build_object(
      'id', s.id,
      'anonymous_code', s.anonymous_code,
      'created_at', s.created_at,
      'answers', s.answers,
      'participants', jsonb_build_object('profile', p.profile)
    ) order by s.created_at desc)
    from public.submissions s
    left join public.participants p on p.id = s.participant_id
  ), '[]'::jsonb);
end;
$$;

revoke all on function public.admin_list_submissions(text) from public;
grant execute on function public.admin_list_submissions(text) to anon, authenticated;
