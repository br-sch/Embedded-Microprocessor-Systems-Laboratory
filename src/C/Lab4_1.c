#include <stdio.h>

/*
 * This program finds and prints the largest number in a given array of integers.
 * It iterates through the array, compares each element, and keeps track of the maximum value found.
 */
#include <stdio.h>

int main() {
    int arr[] = {10, 25, 3, 55, 42};  // Example array of integers
    int n = sizeof(arr) / sizeof(arr[0]);  // Calculate the number of elements in the array
    int max = arr[0];  // Initialize max with the first element

    // Loop through the array to find the largest number
    for (int i = 1; i < n; i++) {
        if (arr[i] > max) {
            max = arr[i];
        }
    }

    printf("The largest number is: %d\n", max);  // Print the largest number
    return 0;
}
