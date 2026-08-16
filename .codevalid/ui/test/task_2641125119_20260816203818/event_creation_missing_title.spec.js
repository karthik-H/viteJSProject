import { test, expect } from "@playwright/test";
import { ExecutionRecorder } from "../../helpers/execution-recorder.js";
import {
  setupAuthenticatedSession,
  setupEventCreationScenario,
} from "../../helpers/mock-api.js";
import { emptyEvents } from "../../mock/mock-data.js";

test("Event creation fails when title is missing", async ({ page }, testInfo) => {
  const recorder = new ExecutionRecorder({
    testId: "event_creation_missing_title",
    testTitle: "Event creation fails when title is missing",
  });

  recorder.record("Set up authenticated session and empty events mocks");
  await setupAuthenticatedSession(page);
  await setupEventCreationScenario(page, { initialEvents: emptyEvents });

  recorder.record("Open the Events page");
  await page.goto("/events");
  await expect(page.getByRole("heading", { name: "Events Management Setup" })).toBeVisible();

  recorder.record("Open the create event form");
  await page.getByRole("button", { name: "Create New Event" }).click();

  recorder.record("Leave title empty and fill remaining required fields");
  await page.locator('[name="startDate"]').fill("2024-06-10");
  await page.locator('[name="endDate"]').fill("2024-06-12");
  await page.locator('[name="location"]').fill("Convention Center");

  recorder.record("Submit the form");
  await page.getByRole("button", { name: "Publish Event" }).click();

  recorder.record("Verify client-side validation and unchanged form values");
  await expect(page.getByText("Title is required")).toBeVisible();
  await expect(page.getByText("Event created successfully!")).toHaveCount(0);
  await expect(page.locator('[name="title"]')).toHaveValue("");
  await expect(page.locator('[name="startDate"]')).toHaveValue("2024-06-10");
  await expect(page.locator('[name="endDate"]')).toHaveValue("2024-06-12");
  await expect(page.locator('[name="location"]')).toHaveValue("Convention Center");

  console.log("CODEVALID_TEST_ASSERTION_OK:event_creation_missing_title");
  await recorder.save(testInfo);
});
