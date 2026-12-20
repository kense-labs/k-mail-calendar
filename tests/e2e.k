import std;
import mail_calendar from "..";

fn main() {
    // 01: valid VCALENDAR REQUEST invite
    let ics = "BEGIN:VCALENDAR\nMETHOD:REQUEST\nBEGIN:VEVENT\nUID:evt-1\nDTSTART:1000\nDTEND:4600\nEND:VEVENT\nEND:VCALENDAR";
    let r = mail_calendar::parse_invite(ics);
    assert(r.ok && r.method == 1 && r.duration_sec == 3600);

    // 02: diagnostics for zero duration, missing UID, unclosed VEVENT
    let e1 = mail_calendar::parse_invite("BEGIN:VCALENDAR\nMETHOD:REQUEST\nBEGIN:VEVENT\nUID:1\nDTSTART:100\nDTEND:100\nEND:VEVENT\nEND:VCALENDAR");
    assert(!e1.ok && e1.rc == 3 && mail_calendar::calendar_diagnostic(e1.rc) == "invalid_event_time_range");
    let e2 = mail_calendar::parse_invite("BEGIN:VCALENDAR\nMETHOD:REQUEST\nBEGIN:VEVENT\nDTSTART:100\nDTEND:200\nEND:VEVENT\nEND:VCALENDAR");
    assert(!e2.ok && e2.rc == 2 && mail_calendar::calendar_diagnostic(e2.rc) == "invalid_calendar_method_or_uid");
    let e3 = mail_calendar::parse_invite("BEGIN:VCALENDAR\nMETHOD:REQUEST");
    assert(!e3.ok && e3.rc == 1 && mail_calendar::calendar_diagnostic(e3.rc) == "malformed_vcalendar_structure");

    // 03: CANCEL invite replay
    let r2 = mail_calendar::parse_invite("BEGIN:VCALENDAR\nMETHOD:CANCEL\nBEGIN:VEVENT\nUID:1\nDTSTART:10\nDTEND:20\nEND:VEVENT\nEND:VCALENDAR");
    assert(r2.ok && r2.method == 2 && r2.duration_sec == 10);
    // diagnostic coverage
    assert(mail_calendar::calendar_diagnostic(0) == "ok");
    assert(mail_calendar::calendar_diagnostic(1) == "malformed_vcalendar_structure");
    assert(mail_calendar::calendar_diagnostic(2) == "invalid_calendar_method_or_uid");
    assert(mail_calendar::calendar_diagnostic(3) == "invalid_event_time_range");
    assert(mail_calendar::calendar_diagnostic(99) == "unknown_calendar_error");
    assert(mail_calendar::calendar_diagnostic(-1) == "unknown_calendar_error");
    // edge coverage
    let r_rep = mail_calendar::parse_invite("BEGIN:VCALENDAR\nMETHOD:REPLY\nBEGIN:VEVENT\nUID:1\nDTSTART:10\nDTEND:20\nEND:VEVENT\nEND:VCALENDAR");
    assert(r_rep.ok && r_rep.method == 3);
    let e_m = mail_calendar::parse_invite("BEGIN:VCALENDAR\nMETHOD:BOGUS\nBEGIN:VEVENT\nUID:1\nDTSTART:10\nDTEND:20\nEND:VEVENT\nEND:VCALENDAR");
    assert(!e_m.ok && e_m.rc == 2);
    print("E2E OK");
}
