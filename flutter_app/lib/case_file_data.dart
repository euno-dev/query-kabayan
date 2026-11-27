/// Evidence is unlocked only by completing real SQL investigations. The
/// limitations protect against presenting an inference as a database fact.
class CaseEvidence {
  const CaseEvidence(this.title, this.fact, this.limit, this.nextLead);
  final String title;
  final String fact;
  final String limit;
  final String nextLead;
}

const List<String> caseActNames = [
  'I  •  THE EMPTY SEAT',
  'II  •  RECORDS FROM LAST YEAR',
  'III  •  MORE THAN A PATTERN',
  'IV  •  THE HELP ELI GAVE',
  'V  •  THE PROMISE WE KEEP',
];

const List<CaseEvidence> caseEvidence = [
  CaseEvidence("Roster projection", "The current roster contains twenty students. Eli is absent from this list.", "A current roster cannot explain a past departure.", "Miguel spots a familiar surname on the printout."),
  CaseEvidence("Check the Santos lead", "Maria Santos appears on the current roster.", "A surname cannot establish identity or kinship.", "Cara wants to check the third-year sign-up sheet one line at a time."),
  CaseEvidence("Put the third-year roster in order", "The sorted third-year list contains six current students.", "This is one cohort in the current year.", "Liza marks two towns on the registrar’s intake map."),
  CaseEvidence("Triage two overlapping registrar leads", "The intake list contains third-year students from Imus or Kawit.", "The town filter leaves other third-year students out.", "Only the first letter on the old ledger tab is legible."),
  CaseEvidence("Search a damaged ledger index", "The S index includes Eli Santos in the 2024–2025 archive.", "Several people share that initial.", "The review ledger repeats the same stamp down the page."),
  CaseEvidence("Read the review outcomes", "The archive uses four distinct scholarship review labels.", "A label does not describe someone’s circumstances.", "Liza gives the group three practice slips before they handle the real queue."),
  CaseEvidence("Read the practice contact slips", "Practice slip 102 has no contact desk filled in.", "These are exercise slips, not student contact information.", "Two trays on the counter hold reviews that still need attention."),
  CaseEvidence("Bring two review queues together", "Eli and Rico have pending reviews. Nina has a denied review.", "Pending does not predict the outcome.", "Cara wants program names on the Tech Fair sheet so volunteers can find their tables."),
  CaseEvidence("Identify the program behind a code", "Each current roster entry can be linked to a named program.", "A program code identifies a program, not a person.", "The two Santos entries look alike on paper. Liza opens the registry."),
  CaseEvidence("Check identity across records", "Registry 21 links Eli Santos to archive 101.", "A matching surname alone cannot link a current and archived record.", "Miguel starts making one tally mark per request."),
  CaseEvidence("Count requests by type", "Emergency aid has two requests. Scholarship and tutoring each have three.", "A request count is not a count of unique people.", "The desk can staff two queues first. Cara asks which reached three requests."),
  CaseEvidence("Find categories needing attention", "Scholarship and tutoring both reach the three-request threshold.", "Frequency alone cannot measure urgency.", "The adviser needs the range of coursework before assigning tutoring shifts."),
  CaseEvidence("Summarize adviser coursework", "First-semester enrollment units range from two to three and average 2.84.", "Course units do not measure personal workload or financial need.", "The request sheet has file numbers where the names should go."),
  CaseEvidence("Name the people behind requests", "The pending requests belong to Eli and Rico.", "A pending request is not a decision.", "Before filing the folders, Cara checks for one with no request slip."),
  CaseEvidence("Find archives with no linked requests", "Archive 105 has no linked support request in this log.", "A missing link says nothing about help sought elsewhere.", "Liza asks how Eli’s file compares with the other files in the request log."),
  CaseEvidence("Compare case requests against peers", "Archive 101 has three requests, above the participating-file average of two.", "Request volume cannot establish motive.", "Miguel remembers the week of the appeal. The group narrows the date window."),
  CaseEvidence("Reconstruct the appeal window", "Four notes fall between September 2 and September 5, including the appeal.", "The window excludes later entries.", "The group checks whose follow-up each dated note describes."),
  CaseEvidence("Connect the follow-up clues", "The September follow-ups belong to Nina, Rico and Eli.", "An administrative note records only the action described.", "Miguel opens the folder while Jodi checks the kinds of notes filed under Eli’s ID."),
  CaseEvidence("Build an evidence summary", "Eli has one appeal, one follow-up and one resolution note.", "Counts cannot convey the contents of the folder.", "Liza asks for the final documented action before the friends open the envelope."),
  CaseEvidence("Present the final case finding", "Eli’s September 8 resolution records his draft peer support desk proposal.", "The private letter and news of Eli’s death come from people.", "Listen to the friends’ final conversation."),
];
