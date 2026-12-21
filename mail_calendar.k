namespace mail_calendar;
import std;
import .internal.mail_calendar_core;

struct InviteSummary {
    ok:           bool = false,
    rc:           i64  = 0,
    method:       i64  = 0,
    duration_sec: i64  = 0,
}

inline fn calendar_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed_vcalendar_structure"; }
    if rc == 2 { return "invalid_calendar_method_or_uid"; }
    if rc == 3 { return "invalid_event_time_range"; }
    return "unknown_calendar_error";
}

inline fn parse_invite(ics: const u8[:]) -> InviteSummary {
    var has_vcal = false;
    var end_vcal = false;
    var has_ev = false;
    var end_ev = false;
    var method: i64 = 0;
    var has_uid = false;
    var dtstart: i64 = -1;
    var dtend:   i64 = -1;

    var start: i64 = 0;
    for i in 0..ics.len + 1 {
        if i == ics.len || ics[i] == 10 {
            var end = i;
            if end > start && ics[end - 1] == 13 { end -= 1; }
            let line = mail_calendar_core::_k_sub(ics[..], start, end);
            if line == "BEGIN:VCALENDAR" { has_vcal = true; }
            else if line == "END:VCALENDAR" { end_vcal = true; }
            else if line == "BEGIN:VEVENT" { has_ev = true; }
            else if line == "END:VEVENT" { end_ev = true; }
            else if line.len > 7 && line[..7] == "METHOD:" { method = mail_calendar_core::parse_method(line[7..]); }
            else if line.len > 4 && line[..4] == "UID:" { has_uid = true; }
            else if line.len > 8 && line[..8] == "DTSTART:" { dtstart = mail_calendar_core::parse_i64(line[8..]); }
            else if line.len > 6 && line[..6] == "DTEND:" { dtend = mail_calendar_core::parse_i64(line[6..]); }
            start = i + 1;
        }
    }
    if !has_vcal || !end_vcal || !has_ev || !end_ev {
        return InviteSummary { ok: false, rc: 1, .. };
    }
    if method == 0 || !has_uid {
        return InviteSummary { ok: false, rc: 2, .. };
    }
    if dtstart < 0 || dtend < 0 || dtstart >= dtend {
        return InviteSummary { ok: false, rc: 3, method: method, .. };
    }
    return InviteSummary { ok: true, rc: 0, method: method, duration_sec: dtend - dtstart };
}
