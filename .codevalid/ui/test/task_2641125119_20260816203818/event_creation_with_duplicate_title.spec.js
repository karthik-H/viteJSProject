import { test, expect } from "@playwright/test";
import { ExecutionRecorder } from "../../helpers/execution-recorder.js";
import {
  setupAuthenticatedSession,
  setupEventCreationScenario,
} from "../../helpers/mock-api.js";
import {
  workshopExistingEvent,
  workshopDuplicateEvent,
} from "../../mock/mock-data.js";

test("Event creation succeeds with duplicate title", async ({ page }, testInfo) => {
  const recorder = new ExecutionRecorder({
    testId: "event_creation_with_duplicate_title",
    testTitle: "Event creation succeeds with duplicate title",
  });

  recorder.record("Set up authenticated session and duplicate-title event creation mocks");
  await setupAuthenticatedSession(page);
  await setupEventCreationScenario(page, {
    initialEvents: [workshopExistingEvent],
    createdEvents: [workshopDuplicateEvent],
  });

  recorder.record("Open the Events page and create form");
  await page.goto("/events");
  await expect(page.getByText("Workshop")).toBeVisible();
  await page.getByRole("button", { name: "Create New Event" }).click();

  recorder.record("Create another event with the same title but different dates");
  await page.locator('[name="title"]').fill("Workshop");
  await page.locator('[name="startDate"]').fill("2024-07-20");
  await page.locator('[name="endDate"]').fill("2024-07-21");
  await page.locator('[name="location"]').fill("Room 101");

  recorder.record("Submit the form");
  await page.getByRole("button", { name: "Publish Event" }).click();

  recorder.record("Verify both events with duplicate title are shown");
  await expect(page.getByText("Event created successfully!")).toBeVisible();
  await expect(page.getByText("Workshop")).toHaveCount(2);
  await expect(page.getByText("2024-07-10 to 2024-07-11")).toBeVisible();
  await expect(page.getByText("2024-07-20 to 2024-07-21")).toBeVisible();

  console.log("CODEVALID_TEST_ASSERTION_OK:event_creation_with_duplicate_title");
  await recorder.save(testInfo);
});
