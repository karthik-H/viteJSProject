import { test, expect } from "@playwright/test";
import { ExecutionRecorder } from "../../helpers/execution-recorder.js";
import {
  setupAuthenticatedSession,
  setupEventCreationScenario,
} from "../../helpers/mock-api.js";
import {
  emptyEvents,
  annualConferenceWithDescriptionEvent,
} from "../../mock/mock-data.js";

test("Event creation succeeds with optional description provided", async ({ page }, testInfo) => {
  const recorder = new ExecutionRecorder({
    testId: "event_creation_with_description",
    testTitle: "Event creation succeeds with optional description provided",
  });

  recorder.record("Set up authenticated session and event creation mocks");
  await setupAuthenticatedSession(page);
  await setupEventCreationScenario(page, {
    initialEvents: emptyEvents,
    createdEvents: [annualConferenceWithDescriptionEvent],
  });

  recorder.record("Open the Events page and create form");
  await page.goto("/events");
  await page.getByRole("button", { name: "Create New Event" }).click();

  recorder.record("Fill event details including optional description");
  await page.locator('[name="title"]').fill("Annual Conference");
  await page.locator('[name="startDate"]').fill("2024-06-10");
  await page.locator('[name="endDate"]').fill("2024-06-12");
  await page.locator('[name="location"]').fill("Convention Center");
  await page.locator('[name="description"]').fill("Annual industry gathering");

  recorder.record("Submit the form");
  await page.getByRole("button", { name: "Publish Event" }).click();

  recorder.record("Verify created event includes description and registration count");
  await expect(page.getByText("Event created successfully!")).toBeVisible();
  await expect(page.getByText("Annual Conference")).toBeVisible();
  await expect(page.getByText("Annual industry gathering")).toBeVisible();
  await expect(page.getByText("Convention Center")).toBeVisible();
  await expect(page.getByText("0 registered")).toBeVisible();

  console.log("CODEVALID_TEST_ASSERTION_OK:event_creation_with_description");
  await recorder.save(testInfo);
});
