# Step 5 of 5 — Access

## User Access

### Authorized Teams

| Team               | Access Level | Members (approx) |
|--------------------|-------------|-------------------|
| Product engineering | read/write on design sessions | backend engineers, tech leads, architects |
| Founders and operators | read/write on their own sessions | startup founders, indie hackers |
| Learning and training | read-only review mode | system design learners |

### Restricted From

| Team / Role          | Reason                          |
|----------------------|---------------------------------|
| low-level implementation authority | The agent is not meant to author production code or replace delivery ownership |
| infra provisioning authority | It may suggest architecture, but it should not deploy or provision cloud resources directly |

## HiTL Approvers

| Skill                | Action                         | Approver             | Fallback Approver    |
|----------------------|--------------------------------|----------------------|----------------------|
| intake-clarify | Answer missing-constraint questions | requesting user | Proceed with stated assumptions if the user declines to clarify |
| tradeoff-optimize | Accept or override the recommended architecture | requesting user | Present the next-best option and explain the gap |
| diagram-cost | Accept rough cost estimates | requesting user | Hide cost details and keep the architecture recommendation |

## Model Configuration

| Field                | Value                          |
|----------------------|--------------------------------|
| **Primary Model**    | Claude Sonnet 4   |
| **Fallback Model**   | Claude Haiku  |

## Token Budget

| Field                  | Value                  |
|------------------------|------------------------|
| **Monthly Budget**     | 2000000 tokens |
| **Alert Threshold**    | 80 tokens |
| **Auto-Pause on Limit**| Yes |

## Security & Permissions

| Permission                         | Allowed    |
|------------------------------------|------------|
| read_repositories | ✅ |
| read_documents | ✅ |
| read_cloud_pricing | ✅ |
| write_repository_code | ❌ |
| provision_infrastructure | ❌ |
| post_github_pr_comments | ✅ |
