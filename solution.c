#include <stdio.h>
#include <string.h>

#define SEATS 24

struct Seat {
    int seat_id;
    int assigned; 
    char last_name[20];
    char first_name[20];
};

void init_seats(struct Seat seats[]);
void main_menu();
void second_menu();
void show_empty_count(struct Seat seats[]);
void show_empty_list(struct Seat seats[]);
void show_seat_list(struct Seat seats[]);
void assign_seat(struct Seat seats[]);
void delete_seat(struct Seat seats[]);

int main() {
    struct Seat outbound[SEATS], inbound[SEATS];
    char choice, sub_choice;
    int running = 1;

    init_seats(outbound);
    init_seats(inbound);

    while (running) {
        main_menu();
        scanf(" %c", &choice);

        struct Seat *current = NULL;

        if (choice == 'a') {
            current = outbound;
        } else if (choice == 'b') {
            current = inbound;
        } else if (choice == 'c') {
            running = 0;
            continue;
        } else {
            printf("Invalid choice.\n");
            continue;
        }

        int back = 0;
        while (!back) {
            second_menu();
            scanf(" %c", &sub_choice);

            if (sub_choice == 'a') {
                show_empty_count(current);
            } else if (sub_choice == 'b') {
                show_empty_list(current);
            } else if (sub_choice == 'c') {
                show_seat_list(current);
            } else if (sub_choice == 'd') {
                assign_seat(current);
            } else if (sub_choice == 'e') {
                delete_seat(current);
            } else if (sub_choice == 'f') {
                back = 1; 
            } else {
                printf("Invalid choice.\n");
            }
        }
    }

    printf("Goodbye!\n");
    return 0;
}

void init_seats(struct Seat seats[]) {
    for (int i = 0; i < SEATS; i++) {
        seats[i].seat_id = i + 1;
        seats[i].assigned = 0;
        strcpy(seats[i].first_name, "");
        strcpy(seats[i].last_name, "");
    }
}

void main_menu() {
    printf("\n--- Main Menu ---\n");
    printf("a) Outbound Flight\n");
    printf("b) Inbound Flight\n");
    printf("c) Quit\n");
    printf("Choice: ");
}

void second_menu() {
    printf("\n--- Second Menu ---\n");
    printf("a) Show number of empty seats\n");
    printf("b) Show list of empty seats\n");
    printf("c) Show all seat assignments\n");
    printf("d) Assign a customer to a seat\n");
    printf("e) Delete a seat assignment\n");
    printf("f) Return to Main menu\n");
    printf("Choice: ");
}

void show_empty_count(struct Seat seats[]) {
    int count = 0;
    for (int i = 0; i < SEATS; i++) {
        if (seats[i].assigned == 0)
            count++;
    }
    printf("Number of empty seats: %d\n", count);
}

void show_empty_list(struct Seat seats[]) {
    printf("Empty seats: ");
    for (int i = 0; i < SEATS; i++) {
        if (seats[i].assigned == 0)
            printf("%d ", seats[i].seat_id);
    }
    printf("\n");
}

void show_seat_list(struct Seat seats[]) {
    printf("Seat assignments:\n");
    for (int i = 0; i < SEATS; i++) {
        if (seats[i].assigned == 1) {
            printf("Seat %d: %s %s\n", seats[i].seat_id,
                   seats[i].first_name, seats[i].last_name);
        }
    }
}

void assign_seat(struct Seat seats[]) {
    int seat;
    printf("Enter seat number (1-24) or 0 to cancel: ");
    scanf("%d", &seat);

    if (seat == 0) return;
    if (seat < 1 || seat > SEATS) {
        printf("Invalid seat number.\n");
        return;
    }

    if (seats[seat - 1].assigned == 1) {
        printf("Seat already taken.\n");
        return;
    }

    printf("Enter first name: ");
    scanf("%s", seats[seat - 1].first_name);
    printf("Enter last name: ");
    scanf("%s", seats[seat - 1].last_name);

    seats[seat - 1].assigned = 1;
    printf("Seat %d assigned to %s %s.\n", seat,
           seats[seat - 1].first_name, seats[seat - 1].last_name);
}

void delete_seat(struct Seat seats[]) {
    int seat;
    printf("Enter seat number to delete (1-24) or 0 to cancel: ");
    scanf("%d", &seat);

    if (seat == 0) return;
    if (seat < 1 || seat > SEATS) {
        printf("Invalid seat number.\n");
        return;
    }

    if (seats[seat - 1].assigned == 0) {
        printf("Seat is already empty.\n");
        return;
    }

    seats[seat - 1].assigned = 0;
    strcpy(seats[seat - 1].first_name, "");
    strcpy(seats[seat - 1].last_name, "");
    printf("Seat %d is now unassigned.\n", seat);
}
