{
  "version": 4,
  "disabled": [],
  "config": {},
  "tags": [
    {
      "id": "be5c52fd-9e3e-4c43-98cc-bfd8fed10c68",
      "name": "通用",
      "skillNames": [
        "brainstorming",
        "diagnosing-superpowers",
        "dispatching-parallel-agents",
        "executing-plans",
        "finishing-a-development-branch",
        "receiving-code-review",
        "requesting-code-review",
        "subagent-driven-development",
        "systematic-debugging",
        "using-git-worktrees",
        "using-superpowers",
        "verification-before-completion",
        "writing-plans",
        "writing-skills"
      ],
      "default": true
    }
  ],
  "sources": [
    {
      "repo": "obra/superpowers",
      "ref": "v7.0.2",
      "root": "skills",
      "commitSha": "22f0b463e7a5e579904dd6211a520321035526f7",
      "skills": [
        "brainstorming",
        "diagnosing-superpowers",
        "dispatching-parallel-agents",
        "executing-plans",
        "finishing-a-development-branch",
        "receiving-code-review",
        "requesting-code-review",
        "subagent-driven-development",
        "systematic-debugging",
        "test-driven-development",
        "using-git-worktrees",
        "using-superpowers",
        "verification-before-completion",
        "writing-plans",
        "writing-skills"
      ],
      "manifest": {
        "skills/brainstorming/builder-check-prompt.md": 881,
        "skills/brainstorming/scripts/frame-template.html": 8094,
        "skills/brainstorming/scripts/helper.js": 5615,
        "skills/brainstorming/scripts/server.cjs": 25699,
        "skills/brainstorming/scripts/start-server.sh": 7315,
        "skills/brainstorming/scripts/stop-server.sh": 3263,
        "skills/brainstorming/SKILL.md": 15190,
        "skills/brainstorming/visual-companion.md": 13413,
        "skills/diagnosing-superpowers/prompts/analyst-common.md": 1582,
        "skills/diagnosing-superpowers/prompts/cost-and-time.md": 1640,
        "skills/diagnosing-superpowers/prompts/plan-adherence.md": 1637,
        "skills/diagnosing-superpowers/prompts/quality-evidence.md": 1476,
        "skills/diagnosing-superpowers/prompts/repeated-work.md": 1469,
        "skills/diagnosing-superpowers/prompts/request-conflicts.md": 1011,
        "skills/diagnosing-superpowers/prompts/scrub-audit.md": 1363,
        "skills/diagnosing-superpowers/prompts/scrub.md": 1471,
        "skills/diagnosing-superpowers/prompts/similar-session.md": 1711,
        "skills/diagnosing-superpowers/prompts/skill-timeline.md": 1646,
        "skills/diagnosing-superpowers/prompts/stumbles.md": 1330,
        "skills/diagnosing-superpowers/references/context-safety.md": 990,
        "skills/diagnosing-superpowers/references/github-issues.md": 1636,
        "skills/diagnosing-superpowers/references/redaction-policy.md": 2243,
        "skills/diagnosing-superpowers/references/session-discovery.md": 1859,
        "skills/diagnosing-superpowers/SKILL.md": 6941,
        "skills/diagnosing-superpowers/templates/bundle-README.md": 3672,
        "skills/diagnosing-superpowers/templates/case.md": 2983,
        "skills/diagnosing-superpowers/templates/issue.md": 2680,
        "skills/diagnosing-superpowers/templates/report.md": 2359,
        "skills/dispatching-parallel-agents/SKILL.md": 6078,
        "skills/executing-plans/scripts/task-done": 1900,
        "skills/executing-plans/scripts/task-start": 1185,
        "skills/executing-plans/SKILL.md": 18364,
        "skills/finishing-a-development-branch/SKILL.md": 7781,
        "skills/receiving-code-review/SKILL.md": 6203,
        "skills/requesting-code-review/code-reviewer.md": 6449,
        "skills/requesting-code-review/SKILL.md": 2974,
        "skills/subagent-driven-development/implementer-prompt.md": 6335,
        "skills/subagent-driven-development/re-review-prompt.md": 4833,
        "skills/subagent-driven-development/references/batching.md": 583,
        "skills/subagent-driven-development/references/cannot-verify.md": 513,
        "skills/subagent-driven-development/references/final-review.md": 2576,
        "skills/subagent-driven-development/references/fix-loop.md": 4314,
        "skills/subagent-driven-development/references/handling-reports.md": 1062,
        "skills/subagent-driven-development/references/preflight.md": 1353,
        "skills/subagent-driven-development/references/resuming.md": 614,
        "skills/subagent-driven-development/scripts/review-package": 2444,
        "skills/subagent-driven-development/scripts/sdd-repo": 2356,
        "skills/subagent-driven-development/scripts/sdd-workspace": 4823,
        "skills/subagent-driven-development/scripts/task-brief": 4769,
        "skills/subagent-driven-development/SKILL.md": 19740,
        "skills/subagent-driven-development/task-reviewer-prompt.md": 9175,
        "skills/systematic-debugging/condition-based-waiting-example.ts": 5054,
        "skills/systematic-debugging/condition-based-waiting.md": 3516,
        "skills/systematic-debugging/defense-in-depth.md": 3650,
        "skills/systematic-debugging/find-polluter.sh": 1986,
        "skills/systematic-debugging/root-cause-tracing.md": 5321,
        "skills/systematic-debugging/SKILL.md": 9530,
        "skills/test-driven-development/SKILL.md": 9578,
        "skills/test-driven-development/writing-good-tests.md": 8268,
        "skills/using-git-worktrees/SKILL.md": 6813,
        "skills/using-superpowers/references/antigravity-tools.md": 1495,
        "skills/using-superpowers/references/claude-code-tools.md": 1469,
        "skills/using-superpowers/references/codex-tools.md": 4762,
        "skills/using-superpowers/references/gemini-tools.md": 4598,
        "skills/using-superpowers/references/hermes-tools.md": 1964,
        "skills/using-superpowers/references/muse-tools.md": 1908,
        "skills/using-superpowers/references/pi-tools.md": 1242,
        "skills/using-superpowers/SKILL.md": 3192,
        "skills/verification-before-completion/SKILL.md": 3646,
        "skills/writing-plans/SKILL.md": 10335,
        "skills/writing-skills/references/anthropic-best-practices.md": 46197,
        "skills/writing-skills/references/bulletproofing.md": 2577,
        "skills/writing-skills/references/CLAUDE_MD_TESTING.md": 5423,
        "skills/writing-skills/references/discovery.md": 7616,
        "skills/writing-skills/references/flowcharts.md": 1262,
        "skills/writing-skills/references/graphviz-conventions.dot": 5970,
        "skills/writing-skills/references/persuasion-principles.md": 5901,
        "skills/writing-skills/references/testing-skills-with-subagents.md": 12557,
        "skills/writing-skills/render-graphs.js": 4968,
        "skills/writing-skills/SKILL.md": 16738
      },
      "localHashes": {
        "brainstorming": "6a6fc133df4352fbdbf64853aa2603964b9426c0a2ff9db42549b266cc0bac1d",
        "diagnosing-superpowers": "45f01f5094412c8b7cd606c6dcd758b93667897773a55e355cd20cb47f42bec8",
        "dispatching-parallel-agents": "c6e00eee2283d793616231bbe3c8ac1d6904f2fb88c8cb3716344cefc0eb4ff1",
        "executing-plans": "d476c643996441fd472cd9f833e4c23b485855432a823ca4d31808c9e5832722",
        "finishing-a-development-branch": "e231520353a4425b53d04f982fe9d0072699071f2c74cb7baf65e244e5f61906",
        "receiving-code-review": "6bb6accc3da005ceb2f125e770c79843b50b20a7b1e95e5b0acab898cf6dbc5b",
        "requesting-code-review": "29a7c4a219b243b2ed07754db0793ac296daaf0770579489300b5d2330c79294",
        "subagent-driven-development": "3a5b2b25dbb89aa5008ca31291f6690b905ea98c97f266af7a307cb2c1c3689a",
        "systematic-debugging": "48a45794b60ab1c5c82dcd0e89accaac682dab923dacf6491140ed4f562fe13c",
        "test-driven-development": "a980b2452c7ad1426e30f23d0687aca6f274e94d2864d9b72dae90fbd2844862",
        "using-git-worktrees": "7c77f419a06cba2e53dc524f47cbc1f8db1a1f72e54900925e4ee907ac21a9db",
        "using-superpowers": "d078c82f345aa86e4956344ddf5f259e015488b2368c160d4e135cffa57eca8d",
        "verification-before-completion": "3b5b2f2c0b4fec835f52a9f689435290c546d62858798fc9198579bc4748ea6f",
        "writing-plans": "2a49c74eeb04b399156597a3803171d6e60df4d7e3002438d617ffcb96ace8a2",
        "writing-skills": "d83ff61b6c4ad8ffbc5e6d530f466b2dd682b9feeecefc66c948e29f3886a1e2"
      }
    }
  ],
  "marketSources": [
    {
      "repo": "anthropics/skills"
    },
    {
      "repo": "nexu-io/open-design",
      "ref": "open-design-v0.27.3"
    },
    {
      "repo": "mattpocock/skills",
      "ref": "v1.3.2"
    },
    {
      "repo": "obra/superpowers",
      "ref": "v7.0.2"
    }
  ],
  "skillStats": {
    "windowDays": 0,
    "frozenBefore": 0,
    "frozenSessions": {},
    "lastFullReconcile": 0,
    "lastTotals": [
      {
        "name": "codex-collab",
        "count": 5,
        "lastUsed": 1796472236181
      }
    ],
    "coldRevisions": {
      "cb2e8334-bca3-46a1-9a4b-8949c58dfdc4": {
        "rev": "3096441554:1970324837265567:503554:1796330403589283300:1796330403589283300",
        "createdAt": 1796330020984,
        "counts": {}
      },
      "session-0c3d1df3-88d8-4b9b-a207-a8e8143987f4": {
        "rev": "3096441554:2533274790578702:1933424:1796323814228915400:1796323814228915400",
        "createdAt": 1796303298877,
        "counts": {}
      },
      "session-102215c3-a63f-4d9d-b12f-f4b066bd844d": {
        "rev": "3096441554:844424930322932:365746:1796328802709506300:1796328802709506300",
        "createdAt": 1796306681223,
        "counts": {}
      },
      "session-29ddf1bb-8b74-4754-8891-910b5c8ded9f": {
        "rev": "3096441554:1688849860396220:299697:1796298762045450000:1796314061742858400",
        "createdAt": 1796296525529,
        "counts": {}
      },
      "session-402bbb49-cfff-403e-afb4-eaa69e344ff6": {
        "rev": "3096441554:1407374883685565:194758:1796302656258489000:1796314061742858400",
        "createdAt": 1796300274599,
        "counts": {}
      },
      "session-a48c99df-5948-4380-9f1c-ff71b8cdf7ac": {
        "rev": "3096441554:1688849860481284:527:1796328828782433800:1796328828782433800",
        "createdAt": 1796327963106,
        "counts": {}
      },
      "session-ab3e71f0-eb07-43ed-b915-9a96e75008dd": {
        "rev": "3096441554:1125899907057869:340:1796327889519919100:1796327889519919100",
        "createdAt": 1796327889296,
        "counts": {}
      },
      "session-b8a4551b-6393-42e0-ba33-caa75781580a": {
        "rev": "3096441554:3940649674152194:1147872:1796324936686451400:1796324936686451400",
        "createdAt": 1796320826543,
        "counts": {}
      },
      "session-ddb5b9e5-8dff-4683-a218-4124c81a8fa1": {
        "rev": "3096441554:3096224744057373:2064546:1796318133269869900:1796318133269869900",
        "createdAt": 1796306704214,
        "counts": {}
      },
      "session-e7c848ec-802a-4700-a646-60a7195c9b36": {
        "rev": "3096441554:2533274790598842:741274:1796327725646784900:1796327725646784900",
        "createdAt": 1796325321425,
        "counts": {}
      },
      "session-6f9b3921-124c-4d86-9b5c-261c7680ea71": {
        "rev": "3096441554:26740122787727305:1135401:1796332513401788600:1796332513401788600",
        "createdAt": 1796329577058,
        "counts": {}
      },
      "session-fbf4e279-cdf9-4df8-9f8e-89f6d3095e8c": {
        "rev": "3096441554:24769797950752714:302725:1796329566367604900:1796329566367604900",
        "createdAt": 1796328630096,
        "counts": {}
      },
      "session-23c4382c-1d18-4854-a70e-6813c935cf12": {
        "rev": "3096441554:1407374883757158:969289:1796380610915691400:1796380610915691400",
        "createdAt": 1796370211559,
        "counts": {}
      },
      "session-caa9e7ec-5105-4691-bb7b-a5e92a399907": {
        "rev": "3096441554:1125899907046503:6037369:1796370732405150000:1796370732405150000",
        "createdAt": 1796329609210,
        "counts": {}
      },
      "session-0a1b3888-c932-437b-b907-6d5950b9781f": {
        "rev": "3096441554:26740122788048431:89569:1796382654847880000:1796382654847880000",
        "createdAt": 1796382645603,
        "counts": {}
      },
      "session-103efbea-4646-475d-8e16-2ab8a4307912": {
        "rev": "3096441554:5066549580917472:87635:1796397091340039200:1796397091340039200",
        "createdAt": 1796397084516,
        "counts": {}
      },
      "session-290b67da-a153-4bec-8306-ea8e9c8cf54e": {
        "rev": "3096441554:17451448556192103:84000:1796396963571906300:1796396963571906300",
        "createdAt": 1796396960924,
        "counts": {}
      },
      "session-6906f9bc-b92a-4d5e-8bf7-31b619d49215": {
        "rev": "3096441554:14073748835669365:89166:1796397460332677300:1796397460332677300",
        "createdAt": 1796397436856,
        "counts": {}
      },
      "session-77ded4c8-edb2-4bda-8ed8-83eef1a32bc4": {
        "rev": "3096441554:24488322974344056:83131:1796396647352247000:1796396647352247000",
        "createdAt": 1796396372815,
        "counts": {}
      },
      "session-881b2815-990c-4278-826d-0a2ab274eaae": {
        "rev": "3096441554:13510798882647686:89521:1796383017018364000:1796383017018364000",
        "createdAt": 1796383007633,
        "counts": {}
      },
      "session-93298eab-7590-4049-b0ee-0ec8357b47cd": {
        "rev": "3096441554:6755399441162336:90694:1796396908246805600:1796396908246805600",
        "createdAt": 1796396893161,
        "counts": {}
      },
      "session-afd29cb2-d26e-4788-81bf-535aeb124619": {
        "rev": "3096441554:4222124650808123:88517:1796385427701075500:1796385427701075500",
        "createdAt": 1796385417861,
        "counts": {}
      },
      "session-e162e3d4-0ecc-4214-9006-1d45a9f3941d": {
        "rev": "3096441554:11258999068633276:84070:1796382610199862000:1796382610199862000",
        "createdAt": 1796382602370,
        "counts": {}
      },
      "session-e92aa289-f89d-419d-a578-c5ed52cd7211": {
        "rev": "3096441554:19140298416860730:131149:1796403138385609400:1796403138385609400",
        "createdAt": 1796382684052,
        "counts": {}
      },
      "session-ef99a622-c1b2-470e-8939-dd466604f621": {
        "rev": "3096441554:14355223812380343:83874:1796397611143753500:1796397611143753500",
        "createdAt": 1796397607959,
        "counts": {}
      },
      "session-fce02e74-9c06-49cd-bb80-78e58c7895ba": {
        "rev": "3096441554:3659174697455462:90622:1796382863452971200:1796382863452971200",
        "createdAt": 1796382849771,
        "counts": {}
      },
      "90298491-0735-47f0-9129-776f4bf00d25": {
        "rev": "3096441554:8162774325159485:725350:1796430473685917000:1796430473685917000",
        "createdAt": 1796429819285,
        "counts": {}
      },
      "d279d36b-57b8-40c1-a454-2a083ee725b7": {
        "rev": "3096441554:1407374883753595:2043615:1796478450360755000:1796478450360755000",
        "createdAt": 1796475718556,
        "counts": {}
      },
      "session-a3119fa5-bd53-4424-9a93-767f8c23b9f6": {
        "rev": "3096441554:21955048183968950:86491:1796401416315804800:1796401416315804800",
        "createdAt": 1796401391102,
        "counts": {}
      }
    }
  },
  "invocationOverrides": [
    "{{DSH_HOME_JSON}}\\skills\\requesting-code-review\\SKILL.md",
    "{{DSH_HOME_JSON}}\\skills\\netlify-deploy\\SKILL.md",
    "{{DSH_HOME_JSON}}\\skills\\render-deploy\\SKILL.md",
    "{{DSH_HOME_JSON}}\\skills\\frontend-design\\SKILL.md",
    "{{DSH_HOME_JSON}}\\skills\\ds-geist\\SKILL.md",
    "{{DSH_HOME_JSON}}\\skills\\web-design-analyzer\\SKILL.md"
  ]
}
