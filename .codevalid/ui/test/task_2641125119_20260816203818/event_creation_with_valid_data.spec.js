import { test, expect } from "@playwright/test";
import { ExecutionRecorder } from "../../helpers/execution-recorder.js";
import {
  setupAuthenticatedSession,
  setupEventCreationScenario,
} from "../../helpers/mock-api.js";
import {
  emptyEvents,
  annualConferenceEvent,
} from "../../mock/mock-data.js";

test("Admin creates a new event with all required fields and valid dates", async ({ page }, testInfo) => {
  const recorder = new ExecutionRecorder({
    testId: "event_creation_with_valid_data",
    testTitle: "Admin creates a new event with all required fields and valid dates",
  });

  recorder.record("Set up authenticated session and event creation mocks");
  await setupAuthenticatedSession(page);
  await setupEventCreationScenario(page, {
    initialEvents: emptyEvents,
    createdEvents: [annualConferenceEvent],
  });

  recorder.record("Open the Events page");
  await page.goto("/events");
  await expect(page.getByRole("heading", { name: "Events Management Setup" })).toBeVisible();

  recorder.record("Open the create event form");
  await page.getByRole("button", { name: "Create New Event" }).click();
  await expect(page.getByRole("heading", { name: "New Event Setup" })).toBeVisible();

  recorder.record("Fill valid event details");
  await page.locator('[name="title"]').fill("Annual Conference");
  await page.locator('[name="startDate"]').fill("2024-06-10");
  await page.locator('[name="endDate"]').fill("2024-06-12");
  await page.locator('[name="location"]').fill("Convention Center");

  recorder.record("Submit the form");
  await page.getByRole("button", { name: "Publish Event" }).click();

  recorder.record("Verify success state and created event visibility");
  await expect(page.getByText("Event created successfully!")).toBeVisible();
  await expect(page.getByText("Annual Conference")).toBeVisible();
  await expect(page.getByText("Convention Center")).toBeVisible();
  await expect(page.getByText("2024-06-10 to 2024-06-12")).toBeVisible();
  await expect(page.getByText("0 registered")).toBeVisible();
  await expect(page.getByText("No description provided.")).toBeVisible();

  console.log("CODEVALID_TEST_ASSERTION_OK:event_creation_with_valid_data");
  await recorder.save(testInfo);
});
