-- The bot now recommends and sends to up to 6 projects (client decision 09-12-2026): the per-conversation
-- limit goes from 4 to 6 leads. Warm leads still do not count. Same body as 20261014000000_warm_leads.sql.
CREATE OR REPLACE FUNCTION public.enforce_bot_lead_limit()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
  if new.channel::text = 'bot' and new.conversation_id is not null and not new.is_warm then
    perform pg_advisory_xact_lock(hashtextextended(new.conversation_id, 0));
    if (select count(*) from public.contact_leads
        where conversation_id = new.conversation_id and not is_warm) >= 6 then
      raise exception using errcode = 'P0429', message = 'Conversation lead limit reached';
    end if;
  end if;
  return new;
end;
$function$;
