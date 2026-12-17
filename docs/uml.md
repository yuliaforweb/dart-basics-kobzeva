# Діаграма класів

```mermaid
classDiagram
    class Person {
        <<abstract>>
        +String id
        +String firstName
        +String lastName
        +DateTime birthDate
        +String fullName*
        +int age*
        +String role*
    }
    class Student {
        +int enrollmentYear
        +List~String~ enrolledCourses
        +Map~String,double~ grades
        +Set~String~ skills
        +double gpa
        +enrollInCourse(courseId)
        +addGrade(courseId, grade)
        +getPassedCourses() List~String~
        +toJson() Map
        +fromJson(json)$ Student
    }
    class Professor {
        +String department
        +double salary
        +List~String~ taughtCourses
        +assignCourse(courseId)
        +withRaise(percent) Professor
    }
    class Course {
        +String id
        +String name
        +int credits
        +String instructor
        +List~String~ prerequisites
        +hasPrerequisites() bool
        +canStudentEnroll(student) bool
    }
    class University {
        +String name
        +addStudent(student)
        +removeStudent(id)
        +findStudentById(id) Student
        +getStudentsByCourse(courseId) List~Student~
        +getAvailableCoursesForStudent(id) List~Course~
        +generateStatistics() Map
    }
    class DataProcessor {
        <<static>>
        +sortStudentsByGPA()
        +groupStudentsByYear()
        +calculateAverageGradesByCourse()
        +generateReport(university)
    }
    class CsvLoader {
        <<static>>
        +parseStudents(content) List~Student~
    }

    Person <|-- Student
    Person <|-- Professor
    University "1" o-- "*" Student
    University "1" o-- "*" Professor
    University "1" o-- "*" Course
    Course ..> Student : перевіряє попередні курси
    DataProcessor ..> University
    DataProcessor ..> Student
    CsvLoader ..> Student
```
