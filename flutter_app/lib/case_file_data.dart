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
  CaseEvidence('Current Student Roster', 'The current list contains twenty students and does not include Eli Santos.', 'It cannot prove that anyone deleted Eli or that he never attended DAVSU.', 'Check whether another Santos is currently enrolled.'),
  CaseEvidence('Another Santos', 'Maria Santos is the student found by the surname filter.', 'Shared surnames do not establish a family connection or identity.', 'Compare the present year-level group.'),
  CaseEvidence('Third-Year Batch', 'Six current students are in year three.', 'Today’s year level does not establish Eli’s historical enrollment.', 'Sort the current names for comparison.'),
  CaseEvidence('Ordered Roster', 'The current list can be sorted consistently by surname.', 'Sorting changes presentation, not the underlying facts.', 'Consult a legitimate historical archive.'),
  CaseEvidence('Eli in the Archive', 'The historical ledger contains Eli Santos in school year 2024–2025.', 'An archived entry does not explain why a student later left.', 'Examine enrollment status.'),
  CaseEvidence('Three Withdrawals', 'Eli, Nina, and Rico are marked withdrawn in the fictional archived records.', 'The same status does not imply the same reason.', 'Count the withdrawals accurately.'),
  CaseEvidence('Withdrawal Count', 'Exactly three archived entries have the withdrawn status.', 'Counts do not describe individual circumstances.', 'Inspect scholarship-review statuses.'),
  CaseEvidence('Reviews Still Pending', 'Eli and Rico have scholarship reviews marked pending.', 'Pending is not equivalent to denied.', 'Follow Eli’s notebook clue.'),
  CaseEvidence('The Letter S', 'The S-surname filter identifies Salcedo, Santos, and Soriano.', 'It is a list of people, not evidence of a secret conspiracy.', 'Compare the distinct review outcomes.'),
  CaseEvidence('Different Outcomes', 'The archive includes pending, denied, approved, and none review labels.', 'Different review labels should not be treated as one outcome.', 'Find overlapping withdrawals and pending reviews.'),
  CaseEvidence('Two Open Files', 'Eli and Rico are both withdrawn and have pending reviews.', 'The overlap alone does not explain their later lives.', 'Make a responsible follow-up list.'),
  CaseEvidence('Follow-Up List', 'Nina’s denied review joins the pending records on a list needing follow-up.', 'No result proves a universal cause of withdrawals.', 'Look at requests for support.'),
  CaseEvidence('Scholarship Requests', 'Scholarship requests were recorded for Eli, Nina, and Rico.', 'Request submission does not prove a favorable or unfavorable decision.', 'Connect request IDs to archived student identities.'),
  CaseEvidence('Names Behind Requests', 'A JOIN links pending support requests to Eli and Rico.', 'The query describes recorded applications, not anyone’s private feelings.', 'Group the types of support being requested.'),
  CaseEvidence('Kinds of Help', 'The support log includes scholarship, tutoring, and emergency requests.', 'Totals cannot tell us who was comfortable asking for help.', 'Inspect Eli’s own requests.'),
  CaseEvidence('Eli Asked Too', 'Eli has pending scholarship and emergency requests and approved tutoring.', 'It cannot establish his personal circumstances beyond these statuses.', 'Review case notes with proper context.'),
  CaseEvidence('Fair-Review Appeal', 'An administrative note records an appeal for fair review for classmates.', 'An appeal proves a request, not the final outcome.', 'Sort the dated follow-up notes.'),
  CaseEvidence('Dated Case Timeline', 'Notes describe appeals, documentation questions, tutoring, and a proposal.', 'Administrative notes are not a complete biography or a cause of death.', 'Focus on Eli’s documented entries.'),
  CaseEvidence('Eli’s Case Notes', 'Eli’s notes include an appeal, a follow-up, and a resolution entry.', 'Records cannot tell us his inner motivations.', 'Retrieve his final recorded proposal.'),
  CaseEvidence('Peer Support Proposal', 'The final entry documents Eli sharing a draft for a peer support desk.', 'The private letter and news of Eli’s death are revealed by people, not SQL.', 'Listen to the friends’ final conversation.'),
];
