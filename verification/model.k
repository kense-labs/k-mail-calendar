import std;
import mail_calendar from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    let docs = [
        "BEGIN:VCALENDAR\nMETHOD:REQUEST\nBEGIN:VEVENT\nUID:a\nDTSTART:10\nDTEND:20\nEND:VEVENT\nEND:VCALENDAR",
        "BEGIN:VCALENDAR\nMETHOD:CANCEL\nBEGIN:VEVENT\nUID:a\nDTSTART:10\nDTEND:11\nEND:VEVENT\nEND:VCALENDAR",
        "BEGIN:VCALENDAR\nMETHOD:REPLY\nBEGIN:VEVENT\nUID:a\nDTSTART:0\nDTEND:5\nEND:VEVENT\nEND:VCALENDAR",
        "BEGIN:VCALENDAR\nMETHOD:REQUEST\nBEGIN:VEVENT\nUID:a\nDTSTART:10\nDTEND:10\nEND:VEVENT\nEND:VCALENDAR",
        "BEGIN:VCALENDAR\nMETHOD:REQUEST\nBEGIN:VEVENT\nUID:a\nDTSTART:20\nDTEND:10\nEND:VEVENT\nEND:VCALENDAR",
        "BEGIN:VCALENDAR\nMETHOD:BAD\nBEGIN:VEVENT\nUID:a\nDTSTART:10\nDTEND:20\nEND:VEVENT\nEND:VCALENDAR",
        "BEGIN:VCALENDAR\nMETHOD:REQUEST\nBEGIN:VEVENT\nDTSTART:10\nDTEND:20\nEND:VEVENT\nEND:VCALENDAR",
        "BEGIN:VCALENDAR\nEND:VCALENDAR",
    ];
    let exp_ok = [true, true, true, false, false, false, false, false];
    let durs = [10, 1, 5, 0, 0, 0, 0, 0];
    for i in 8 {
        let r = mail_calendar::parse_invite(docs[i]);
        let post = if exp_ok[i] {
            r.rc == 0 && r.duration_sec == durs[i] && r.method >= 1
        } else {
            r.rc != 0 && r.duration_sec == 0
        };
        law(i, exp_ok[i], r.ok, post);
    }
}
