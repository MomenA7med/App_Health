class ApiUrls {
  /// Endpoints
  /// Authentication
  static const loginWithPassword = "/api/auth/login";
  static const register = "/api/patients/register";

  /// Medical Specialties
  static const medicalSpecialties = "/api/medical-specialties";
  static const emergencySpecialties = "/api/emergency/specialties";
  static const emergencyDoctors = "/api/emergency/doctors";

  /// My requests (prescription / lab / radiology requests sent by the patient)
  static const myRequests = "/api/v1/requests";
  static String requestDetails(String requestId) =>
      "/api/v1/requests/$requestId";
  static String requestTargetReply(String requestId, String targetId) =>
      "/api/v1/requests/$requestId/targets/$targetId/reply";
  static String requestTargetConfirm(String requestId, String targetId) =>
      "/api/v1/requests/$requestId/targets/$targetId/confirm";
  static String requestCancel(String requestId) =>
      "/api/v1/requests/$requestId/cancel";

  /// Calls
  static const calls = "/api/calls";
  static String callDetails(String callId) => "/api/calls/$callId";
  static String callToken(String callId) => "/api/calls/$callId/token";
  static String callJoin(String callId) => "/api/calls/$callId/join";
  static String callLeave(String callId) => "/api/calls/$callId/leave";
  static String callEnd(String callId) => "/api/calls/$callId/end";
  static String callCancel(String callId) => "/api/calls/$callId/cancel";
  static String callAccept(String callId) => "/api/calls/$callId/accept";
  static String callReject(String callId) => "/api/calls/$callId/reject";
  static const myCalls = "/api/calls/my-calls";
  static const callsHub = "/hubs/calls";

  /// Chat
  static const chatConversations = "/api/chat/conversations";
  static const chatStart = "/api/chat/conversations/start";
  static String chatMessages(String conversationId) =>
      "/api/chat/conversations/$conversationId/messages";
  static const chatHub = "/hubs/chat";

  /// Push device tokens (proposed to the backend, not yet confirmed)
  static const devices = "/api/devices";
  static String specialtyDoctors(String specialtyId) =>
      "/api/medical-specialties/$specialtyId/doctors";

  /// Doctors
  static String doctorProfile(String doctorId) => "/api/doctors/$doctorId";
  static String doctorReviews(String doctorId) =>
      "/api/doctors/$doctorId/reviews";

  /// Lookups / Filters
  static const insuranceCompanies = "/api/insurance-companies";
  static const governorates = "/api/governorates";

  /// Medical centers
  static const medicalCenterSpecialties = "/api/v1/medical-centers/specialties";
  static const medicalCentersFilter = "/api/v1/medical-centers/filter";
  static String medicalCenterProfile(String id) =>
      "/api/v1/medical-centers/$id";
  static String medicalCenterFavorite(String id) =>
      "/api/v1/medical-centers/$id/favorites";

  /// Optical centers
  static const opticalCenterServices = "/api/v1/optical-centers/services";
  static const opticalCentersFilter = "/api/v1/optical-centers/filter";
  static String opticalCenterProfile(String id) =>
      "/api/v1/optical-centers/$id";
  static String opticalCenterFavorite(String id) =>
      "/api/v1/optical-centers/$id/favorites";

  /// Hospitals
  static const hospitalsFilter = "/api/hospitals/filter";
  static String hospitalProfile(String hospitalId) =>
      "/api/hospitals/$hospitalId";

  /// Pharmacies
  static const pharmaciesFilter = "/api/pharmacies/filter";
  static String pharmacyProfile(String pharmacyId) =>
      "/api/pharmacies/$pharmacyId";
  static const sendPrescription = "/api/pharmacies/send-prescription";

  /// Addresses
  static const userAddresses = "/api/patients/me/addresses";
  static String setDefaultAddress(String addressId) =>
      "$userAddresses/$addressId/default";

  static const refreshToken = "/auth/refresh-token";

  /// Tasks
  static taskSummary(int year) => "/BAU/api/SubTask/Summary/$year";
  static const taskList = "/BAU/api/SubTask/GetAll";
  static const taskDetails = "/BAU/api/SubTask/GetDetails";
  static const taskHistory = "/BAU/api/SubTask/History/";
  static const taskAttachments = "/BAU/api/SubTask/Attachments/";
  static const taskComments = "/BAU/api/SubTask/Comments/";
  static const uploadFile = "/FileService/api/Attachment/Upload";
  static const addComment = "/BAU/api/SubTask/Comments/Add";
  static const addFile = "/BAU/api/SubTask/AddFile";
  static const updateStatus = "/BAU/api/SubTask/UpdateStatus";
  static const updateProgress = "/BAU/api/SubTask/UpdateProgress";
  static const downloadFile = "/FileService/api/Attachment/DownloadFile/";
  static const deleteComment = "/BAU/api/SubTask/Comments/Delete/";
  static const verifyTask = "/BAU/api/SubTask/Verify";
  static const updateComment = "/BAU/api/SubTask/Comments/Update";
  static const deleteFile = "/BAU/api/SubTask/DeleteFile";
  static const deleteFileInComment = "/BAU/api/SubTask/Comments/DeleteFile";
  static const deleteTask = "/BAU/api/SubTask/Delete/";
  static String relatedActivityLookups(int year) =>
      "/BAU/api/MainTask/get/$year?hasCreatePermission=true";

  /// User Profile
  static const userProfile = "/UserManagement/api/Profile/Get";
  static const createTask = "/BAU/api/SubTask/Create";
  static const updateTask = "/BAU/api/SubTask/Update";
  static String getTaskDetails(int taskId) => "/BAU/api/SubTask/Get/$taskId";
  static const assigneesList =
      "/UserManagement/api/User/GetEmployeesInGroup/Recursive";
}
