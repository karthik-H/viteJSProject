import { test, expect } from "@playwright/test";
import { ExecutionRecorder } from "../../helpers/execution-recorder.js";
import {
  setupAuthenticatedSession,
  setupEventCreationScenario,
} from "../../helpers/mock-api.js";
import {
  sortedEventList,
  eventA,
  eventB,
  eventC,
} from "../../mock/mock-data.js";

test("Event list is displayed sorted by start date ascending", async ({ page }, testInfo) => {
  const recorder = new ExecutionRecorder({
    testId: "event_list_display_sorted_by_start_date",
    testTitle: "Event list is displayed sorted by start date ascending",
  });

  recorder.record("Set up authenticated session and pre-seeded events mocks");
  await setupAuthenticatedSession(page);
  await setupEventCreationScenario(page, { initialEvents: sortedEventList });

  recorder.record("Open the Events page");
  await page.goto("/events");
  await expect(page.getByRole("heading", { name: "Events Management Setup" })).toBeVisible();

  recorder.record("Verify seeded events are visible");
  await expect(page.getByText(eventA.title)).toBeVisible();
  await expect(page.getByText(eventB.title)).toBeVisible();
  await expect(page.getByText(eventC.title)).toBeVisible();

  recorder.record("Verify ascending start-date order in rendered titles");
  const titles = await page.locator("h3.text-lg").allTextContents();
  const filteredTitles = titles.map((value) => value.trim()).filter(Boolean);
  expect(filteredTitles).toEqual([eventA.title, eventC.title, eventB.title]);

  console.log("CODEVALID_TEST_ASSERTION_OK:event_list_display_sorted_by_start_date");
  await recorder.save(testInfo);
});
