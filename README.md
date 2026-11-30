# Course Projects — Computer Engineering (PUCP)

A structured archive of laboratory assignments, systems programming exercises, data structure implementations, and database engineering projects completed during my Computer Engineering (*Ingeniería Informática*) degree at **Pontificia Universidad Católica del Perú (PUCP)**.

This repository serves both as an academic log and as practical evidence of low-level problem-solving, memory management, algorithmic analysis, and relational database design.

---

## Repository Architecture

Projects are organized chronologically by academic semester and grouped by course:

```text
course-projects/
├── 5th-semester/
│   ├── algorithm/      # Data structures, recursion, and algorithmic paradigms (C++)
│   ├── data-base/      # Relational modeling, SQL DDL/DML, and PL/SQL programming (Oracle)
│   └── progra-2/       # Low-level memory management, pointers, OOP, and STL (C / C++)
└── 6th-semester/       # Upcoming coursework (In preparation)
```

---

## 5th Semester — Course Breakdown

### 1. Algorithmics ([`./5th-semester/algorithm`](./5th-semester/algorithm))
Focused on designing efficient algorithms, analyzing time/space complexity, and implementing fundamental data structures from scratch without relying on high-level abstractions.

* **Technologies:** `C++`, `CMake`, `GCC / Clang`
* **Core Implementations:**
  * **Linear Data Structures:** Singly/doubly linked lists, circular lists, stacks, and queues built with manual pointer manipulation.
  * **Trees & Hierarchical Structures:** Binary Search Trees (BST), AVL self-balancing trees (rotations, height balancing), and recursive tree traversals (in-order, pre-order, post-order, level-order).
  * **Algorithmic Paradigms:** Recursion, backtracking, divide-and-conquer, and exhaustive search problems.
* **Key Focus:** Pointer safety, recursive state tracing, and asymptotic complexity optimization ($O(\log n)$, $O(n \log n)$).

---

### 2. Programming 2 ([`./5th-semester/progra-2`](./5th-semester/progra-2))
Transition from procedural programming in C to modern object-oriented and generic programming in C++, emphasizing strict memory control and modular architecture.

* **Technologies:** `C`, `C++`, `CMake`, `Make`
* **Core Implementations:**
  * **Procedural C & Low-Level Memory:** Dynamic memory allocation (`malloc`, `calloc`, `realloc`, `free`), multi-level pointers, generic `void*` data structures, and function pointers for callbacks/comparators.
  * **Object-Oriented C++:** Encapsulation, inheritance, runtime polymorphism (virtual tables, abstract classes), operator overloading, and RAII principles.
  * **Generic Programming & STL:** Custom class/function templates, iterators, lambda expressions, and standard containers (`std::vector`, `std::map`, `std::list`).
* **Key Focus:** Zero memory leaks, strict separation of interface (`.hpp`) and implementation (`.cpp`), and compiler warning compliance (`-Wall -Wextra`).

---

### 3. Databases ([`./5th-semester/data-base`](./5th-semester/data-base))
End-to-end relational database design, normalization, complex querying, and procedural server-side database programming.

* **Technologies:** `Oracle SQL`, `PL/SQL`, `Oracle DataGrip`
* **Core Implementations:**
  * **Database Modeling & DDL:** Entity-Relationship Diagrams (ERD), relational schema translation, normalization (1NF–3NF), primary/foreign key constraints, sequences, and indexes.
  * **Advanced SQL Queries:** Multi-table joins, subqueries, Common Table Expressions (CTEs), aggregate analytics, and updatable/read-only views.
  * **PL/SQL Programming:** Anonymous blocks, stored procedures, user-defined functions, explicit/implicit cursors, exception handling, and DML triggers for automated business rule enforcement.
* **Key Focus:** Data integrity, transactional consistency, and encapsulating business logic at the database layer.

---

## 6th Semester — Upcoming

This section will incorporate laboratories and software engineering projects from the 6th semester, covering topics such as software requirements engineering, information systems architecture, and advanced software development.

---

## How to Build & Run

Each lab directory inside `algorithm/` and `progra-2/` is self-contained. To compile a C/C++ lab using CMake:

* `cd 5th-semester/<course>/<lab-folder>`
* `cmake -B build`
* `cmake --build build`
* `./build/<executable-name>`

For `data-base/` scripts, execute the `.sql` files in order (`DDL` schema creation first, followed by `DML` seed data and `PL/SQL` blocks) against an Oracle Database instance using SQL*Plus, SQL Developer, or JetBrains DataGrip.

---

## Development Environment & Conventions

* **Operating System:** Arch Linux (Wayland / Hyprland)
* **Toolchains & IDEs:** GCC, Clang, CMake, JetBrains CLion, JetBrains DataGrip
* **Coding Standards:**
  * English-only identifiers (`snake_case` for variables and functions, `PascalCase` for classes and structs).
  * Explicit memory ownership and leak-free execution.

---

## Academic Integrity

All code in this repository represents my personal work for academic evaluation at PUCP. If you are currently taking these courses, please use this repository strictly as a reference and respect the university's academic integrity guidelines.
