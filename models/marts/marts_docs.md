# Business documentation

{% docs employee_entity %}

### Employees

This model contains information about people working in the organization.

It helps understand who works in the company, which professional area they belong to, what skills they have, and when their employment started or ended.

Each record represents an employee's employment information at a particular point in time. The model also contains information about whether the employee is currently active.

Business users can use this model to analyze workforce composition, employee activity, professional areas, and employment periods.

{% enddocs %}

{% docs interview_entity %}

### Interviews

This model describes interviews conducted with candidates during the recruitment process.

It brings together the current interview information and the history of important status changes. It helps understand when an interview was requested, scheduled, started, moved to feedback, and completed.

The model also calculates two useful time measures:

- Interview duration — the time between the interview starting and feedback being requested.
- Feedback delay — the time between feedback being requested and the interview being completed.

Business users can use this model to monitor recruitment progress, understand interview timelines, and identify delays in the process.

{% enddocs %}

{% docs interview_time_traps_entity %}

### Interview Time Traps

This model highlights important waiting periods in the recruitment process.

It measures the time between selected interview events, either within the same interview or between different interviews belonging to the same candidate.

For example, it can show:

- How much time passes between an interview starting and feedback being requested.
- How much time passes between a completed technical interview and the creation of a project interview.
- How much time passes between a completed project interview and the creation of a technical interview.

These measurements help recruitment teams identify process bottlenecks and understand where candidates spend the most time waiting.

{% enddocs %}

{% docs employee_work_start_date %}

### Work Start Date

The date when an employee started working in the organization.

This information helps analyze employee tenure and understand when people joined the company.

{% enddocs %}