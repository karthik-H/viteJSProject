export const authUser = {
  id: "user-1",
  username: "johndoe",
  email: "john@example.com",
  fullName: "John Doe",
  phone: "+1 (555) 000-0000",
  organization: "Acme Corp",
};

export const authSession = {
  user: authUser,
  token: "mock-valid-token",
};

export const emptyEvents = [];

export const annualConferenceEvent = {
  id: "event-annual-conference-1",
  title: "Annual Conference",
  description: "",
  startDate: "2024-06-10",
  endDate: "2024-06-12",
  location: "Convention Center",
  registrationCount: 0,
};

export const annualConferenceWithDescriptionEvent = {
  id: "event-annual-conference-2",
  title: "Annual Conference",
  description: "Annual industry gathering",
  startDate: "2024-06-10",
  endDate: "2024-06-12",
  location: "Convention Center",
  registrationCount: 0,
};

export const eventA = {
  id: "event-a",
  title: "Event A",
  description: "First chronologically",
  startDate: "2024-05-01",
  endDate: "2024-05-02",
  location: "Hall A",
  registrationCount: 0,
};

export const eventB = {
  id: "event-b",
  title: "Event B",
  description: "Last chronologically",
  startDate: "2024-07-15",
  endDate: "2024-07-16",
  location: "Hall B",
  registrationCount: 0,
};

export const eventC = {
  id: "event-c",
  title: "Event C",
  description: "Middle chronologically",
  startDate: "2024-06-10",
  endDate: "2024-06-11",
  location: "Hall C",
  registrationCount: 0,
};

export const sortedEventList = [eventB, eventC, eventA];

export const workshopExistingEvent = {
  id: "event-workshop-1",
  title: "Workshop",
  description: "Existing workshop",
  startDate: "2024-07-10",
  endDate: "2024-07-11",
  location: "Room 100",
  registrationCount: 0,
};

export const workshopDuplicateEvent = {
  id: "event-workshop-2",
  title: "Workshop",
  description: "Duplicate title allowed",
  startDate: "2024-07-20",
  endDate: "2024-07-21",
  location: "Room 101",
  registrationCount: 0,
};
