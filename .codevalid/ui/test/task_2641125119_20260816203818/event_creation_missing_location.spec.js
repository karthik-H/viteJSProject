import { test, expect } from "@playwright/test";
import { ExecutionRecorder } from "../../helpers/execution-recorder.js";
import {
  setupAuthenticatedSession,
  setupEventCreationScenario,
} from "../../helpers/mock-api.js";
import { emptyEvents } from "../../mock/mock-data.js";

test("Event creation fails when location is missing", async ({ page }, testInfo) => {
  const recorder = new ExecutionRecorder({
    testId: "event_creation_missing_location",
    testTitle: "Event creation fails when location is missing",
  });

  recorder.record("Set up authenticated session and empty events mocks");
  await setupAuthenticatedSession(page);
  await setupEventCreationScenario(page, { initialEvents: emptyEvents });

  recorder.record("Open the Events page and create form");
  await page.goto("/events");
  await page.getByRole("button", { name: "Create New Event" }).click();

  recorder.record("Fill all required fields except location");
  await page.locator('[name="title"]').fill("Annual Conference");
  await page.locator('[name="startDate"]').fill("2024-06-10");
  await page.locator('[name="endDate"]').fill("2024-06-12");

  recorder.record("Submit the form");
  await page.getByRole("button", { name: "Publish Event" }).click();

  recorder.record("Verify location validation and form preservation");
  await expect(page.getByText("Location is required")).toBeVisible();
  await expect(page.getByText("Event created successfully!")).toHaveCount(0);
  await expect(page.locator('[name="title"]')).toHaveValue("Annual Conference");
  await expect(page.locator('[name="startDate"]')).toHaveValue("2024-06-10");
  await expect(page.locator('[name="endDate"]')).toHaveValue("2024-06-12");
  await expect(page.locator('[name="location"]')).toHaveValue("");

  console.log("CODEVALID_TEST_ASSERTION_OK:event_creation_missing_location");
  await recorder.save(testInfo);
});
