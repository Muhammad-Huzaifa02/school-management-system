import '../domain/attendance_model.dart';
import '../domain/timetable_model.dart';
import '../domain/homework_model.dart';

class AcademicsMockRepository {
  static List<SectionAttendanceSession> getInitialAttendanceSessions() {
    return [
      SectionAttendanceSession(
        id: 'att-10a-today',
        grade: 'Grade 10',
        section: 'A',
        date: '2026-11-23',
        markedByTeacher: 'Muhammad Naveed',
        records: [
          const StudentAttendanceRecord(
            studentId: 'std-001',
            rollNumber: '10A-01',
            studentName: 'Muhammad Ali Khan',
            status: AttendanceStatus.present,
          ),
          const StudentAttendanceRecord(
            studentId: 'std-002',
            rollNumber: '10A-02',
            studentName: 'Hamza Bilal',
            status: AttendanceStatus.present,
          ),
          const StudentAttendanceRecord(
            studentId: 'std-003',
            rollNumber: '10A-03',
            studentName: 'Ahmed Raza',
            status: AttendanceStatus.late,
            remarks: 'Arrived 15 mins late due to transport delay',
          ),
          const StudentAttendanceRecord(
            studentId: 'std-004',
            rollNumber: '10A-04',
            studentName: 'Zain Ul Abideen',
            status: AttendanceStatus.absent,
            remarks: 'Parent notified via SMS',
          ),
          const StudentAttendanceRecord(
            studentId: 'std-005',
            rollNumber: '10A-05',
            studentName: 'Usman Farooq',
            status: AttendanceStatus.present,
          ),
          const StudentAttendanceRecord(
            studentId: 'std-006',
            rollNumber: '10A-06',
            studentName: 'Saad Rafique',
            status: AttendanceStatus.leave,
            remarks: 'Medical leave approved by VP',
          ),
        ],
      ),
      SectionAttendanceSession(
        id: 'att-9b-today',
        grade: 'Grade 9',
        section: 'B',
        date: '2026-11-23',
        markedByTeacher: 'Farhan Akhtar',
        records: [
          const StudentAttendanceRecord(
            studentId: 'std-007',
            rollNumber: '9B-01',
            studentName: 'Abdullah Qasim',
            status: AttendanceStatus.present,
          ),
          const StudentAttendanceRecord(
            studentId: 'std-008',
            rollNumber: '9B-02',
            studentName: 'Bilal Javed',
            status: AttendanceStatus.present,
          ),
          const StudentAttendanceRecord(
            studentId: 'std-009',
            rollNumber: '9B-03',
            studentName: 'Omer Farooq',
            status: AttendanceStatus.present,
          ),
        ],
      ),
    ];
  }

  static List<TimetablePeriod> getTimetableForGrade10A() {
    return const [
      TimetablePeriod(
        periodNumber: 1,
        timeSlot: '08:00 AM - 08:45 AM',
        subject: 'Physics',
        teacherName: 'Muhammad Naveed',
        roomNumber: 'Room 204 (Science Wing)',
        grade: 'Grade 10',
        section: 'A',
      ),
      TimetablePeriod(
        periodNumber: 2,
        timeSlot: '08:45 AM - 09:30 AM',
        subject: 'Mathematics',
        teacherName: 'Prof. Tariq Mahmood',
        roomNumber: 'Room 204',
        grade: 'Grade 10',
        section: 'A',
        hasSubstitution: true,
        substituteTeacherName: 'Muhammad Naveed (Covering)',
      ),
      TimetablePeriod(
        periodNumber: 3,
        timeSlot: '09:30 AM - 10:15 AM',
        subject: 'Chemistry',
        teacherName: 'Dr. Asim Farooq',
        roomNumber: 'Chemistry Lab A',
        grade: 'Grade 10',
        section: 'A',
      ),
      TimetablePeriod(
        periodNumber: 4,
        timeSlot: '10:15 AM - 11:00 AM',
        subject: 'English Compulsory',
        teacherName: 'Sajjad Haider',
        roomNumber: 'Room 204',
        grade: 'Grade 10',
        section: 'A',
      ),
      TimetablePeriod(
        periodNumber: 5,
        timeSlot: '11:30 AM - 12:15 PM',
        subject: 'Computer Science',
        teacherName: 'Kamran Ali',
        roomNumber: 'Computer Lab 1',
        grade: 'Grade 10',
        section: 'A',
      ),
      TimetablePeriod(
        periodNumber: 6,
        timeSlot: '12:15 PM - 01:00 PM',
        subject: 'Urdu',
        teacherName: 'Zia Ul Hassan',
        roomNumber: 'Room 204',
        grade: 'Grade 10',
        section: 'A',
      ),
      TimetablePeriod(
        periodNumber: 7,
        timeSlot: '01:00 PM - 01:45 PM',
        subject: 'Pakistan Studies',
        teacherName: 'Rana Abdul Rehman',
        roomNumber: 'Room 204',
        grade: 'Grade 10',
        section: 'A',
      ),
    ];
  }

  static List<HomeworkModel> getInitialHomeworks() {
    return [
      const HomeworkModel(
        id: 'hw-001',
        title: 'Electromagnetic Induction & Faraday\'s Law',
        description: 'Complete numerical problems 12.1 through 12.8 from textbook chapter 12. Write derivation of induced EMF.',
        subject: 'Physics',
        grade: 'Grade 10',
        section: 'A',
        assignedDate: '2026-11-21',
        dueDate: '2026-11-25',
        assignedByTeacher: 'Muhammad Naveed',
        totalStudents: 40,
        submittedCount: 32,
        reviewedCount: 20,
        attachmentName: 'physics_ch12_problems.pdf',
      ),
      const HomeworkModel(
        id: 'hw-002',
        title: 'Quadratic Equations & Synthetic Division',
        description: 'Solve Exercise 2.4 problems 1-10 on notebook. Review roots of discriminant.',
        subject: 'Mathematics',
        grade: 'Grade 10',
        section: 'A',
        assignedDate: '2026-11-22',
        dueDate: '2026-11-26',
        assignedByTeacher: 'Prof. Tariq Mahmood',
        totalStudents: 40,
        submittedCount: 28,
        reviewedCount: 15,
        attachmentName: 'math_unit2_supplement.pdf',
      ),
      const HomeworkModel(
        id: 'hw-003',
        title: 'Essay: The Role of AI in Modern Education',
        description: 'Write a 300-word essay with formal introduction, body paragraphs on ethical considerations, and conclusion.',
        subject: 'English Compulsory',
        grade: 'Grade 10',
        section: 'A',
        assignedDate: '2026-11-20',
        dueDate: '2026-11-24',
        assignedByTeacher: 'Sajjad Haider',
        totalStudents: 40,
        submittedCount: 38,
        reviewedCount: 35,
      ),
    ];
  }

  static List<TeacherSubstitution> getInitialSubstitutions() {
    return [
      const TeacherSubstitution(
        id: 'sub-001',
        originalTeacher: 'Prof. Tariq Mahmood',
        substituteTeacher: 'Muhammad Naveed',
        date: '2026-11-23',
        period: 'Period 2 (08:45 AM - 09:30 AM)',
        grade: 'Grade 10',
        section: 'A',
        subject: 'Mathematics',
        reason: 'Principal engaged in Board of Governors institutional review.',
        isApprovedByVP: true,
      ),
      const TeacherSubstitution(
        id: 'sub-002',
        originalTeacher: 'Zia Ul Hassan',
        substituteTeacher: 'Rana Abdul Rehman (VP)',
        date: '2026-11-23',
        period: 'Period 4 (10:15 AM - 11:00 AM)',
        grade: 'Grade 9',
        section: 'B',
        subject: 'Urdu',
        reason: 'Emergency personal leave.',
        isApprovedByVP: true,
      ),
    ];
  }
}
