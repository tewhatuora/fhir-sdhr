Instance: OperationOutcomeParticipatePreferencesNotKnown
InstanceOf: OperationOutcome
Description: "Example OperationOutcome returned on a write request when no participation preferences are recorded for the patient at the facility."
Usage: #example
* issue[0].severity = #information
* issue[0].code = #informational
* issue[0].details.coding[0] = $sdhr-outcome-codes#sdhr-participation-status-unknown "SDHR Participation Status Unknown"
* issue[0].details.text = "The Shared Digital Health Record service has no record of participation preferences for this patient. Please use the $participate operation to indicate the patients participation preferences."