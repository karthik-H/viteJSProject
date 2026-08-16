import { test, expect } from "@playwright/test";
import { ExecutionRecorder } from "../../helpers/execution-recorder.js";
import {
  setupAuthenticatedSession,
  setupEventCreationScenario,
} from "../../helpers/mock-api.js";
import { emptyEvents } from "../../mock/mock-data.js";

test("Event creation fails when all mandatory fields are empty", async ({ page }, testInfo) => {
  const recorder = new ExecutionRecorder({
    testId: "event_creation_empty_fields",
    testTitle: "Event creation fails when all mandatory fields are empty",
  });

  recorder.record("Set up authenticated session and empty events mocks");
  await setupAuthenticatedSession(page);
  await setupEventCreationScenario(page, { initialEvents: emptyEvents });

  recorder.record("Open the Events page and create form");
  await page.goto("/events");
  await page.getByRole("button", { name: "Create New Event" }).click();

  recorder.record("Submit the empty form");
  await page.getByRole("button", { name: "Publish Event" }).click();

  recorder.record("Verify all required field validation messages and unchanged empty values");
  await expect(page.getByText("Title is required")).toBeVisible();
  await expect(page.getByText("Location is required")).toBeVisible();
  await expect(page.getByText("Start date is required")).toBeVisible();
  await expect(page.getByText("End date is required")).toBeVisible();
  await expect(page.locator('[name="title"]')).toHaveValue("");
  await expect(page.locator('[name="startDate"]')).toHaveValue("");
  await expect(page.locator('[name="endDate"]')).toHaveValue("");
  await expect(page.locator('[name="location"]')).toHaveValue("");

  console.log("CODEVALID_TEST_ASSERTION_OK:event_creation_empty_fields");
  await recorder.save(testInfo);
});
