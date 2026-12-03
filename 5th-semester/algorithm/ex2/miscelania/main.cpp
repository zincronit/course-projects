//
// Created by zincronit on 12/1/26.
//
#include <climits>
#include <iostream>
#include <queue>
#include <stack>
#include <vector>
#include <algorithm>
#include <iomanip>

void reverse_kth_elements(std::queue<int>& queue, int k)
{
    if (k > queue.size()) return;

    std::stack<int> stack;

    for (int i = 0; i < k; i++)
    {
        stack.push(queue.front());
        queue.pop();
    }
    std::size_t queue_size = queue.size();
    while (not stack.empty())
    {
        queue.push(stack.top());
        stack.pop();
    }
    for (std::size_t i = queue_size; i > 0; i--)
    {
        int temp = queue.front();
        queue.pop();
        queue.push(temp);
    }

    while (not queue.empty())
    {
        std::cout << queue.front() << " ";
        queue.pop();
    }
}

void remove_consecutive_duplicates(std::queue<char>& queue)
{
    if (queue.empty()) return;
    std::size_t queue_size = queue.size();
    char last_letter = queue.front();
    queue.pop();
    queue.push(last_letter);
    for (std::size_t i = 1; i < queue_size; i++)
    {
        char current_letter = queue.front();
        queue.pop();
        if (last_letter != current_letter)
        {
            queue.push(current_letter);
            last_letter = current_letter;
        }
    }
    while (not queue.empty())
    {
        std::cout << queue.front() << " ";
        queue.pop();
    }
}

void generate_binary_sequence(int n)
{
    std::queue<int> queue;
    queue.push(1);
    for (int i = 0; i < n; i++)
    {
        int current = queue.front();
        queue.pop();
        std::cout << current << " ";
        queue.push(current * 10);
        queue.push(current * 10 + 1);
    }
}

int count_number(std::vector<int>& array, int left, int right, int value)
{
    if (left > right) return 0;
    int mid = (left + right) / 2;
    if (array[mid] > value) return count_number(array, left, mid - 1, value);
    if (array[mid] < value) return count_number(array, mid + 1, right, value);
    if (array[mid] == value)
        return 1 + count_number(array, left, mid - 1, value) + count_number(array, mid + 1, right, value);
}

int find_unique_element(std::vector<int>& array, int left, int right)
{
    if (left == right) return array[left];
    int mid = (left + right) / 2;

    if (mid % 2 == 0)
    {
        return array[mid + 1] == array[mid]
                   ? find_unique_element(array, mid + 2, right)
                   : find_unique_element(array, left, mid);
    }
    else
        return array[mid - 1]
               == array[mid]
                   ? find_unique_element(array, mid + 1, right)
                   : find_unique_element(array, left, mid - 1);
}

// int find_curve_element(std::vector<int>& array, int left , int right)
// {
//     if (left == right) return array[left];
//
//     int mid = (left + right) / 2;
//
//     if (array[mid] < array[mid - 1])
// }

int middle_sum(std::vector<int>& array, int left, int mid, int right)
{
    int sum = 0, max_sum1 = INT_MIN, max_sum2 = INT_MIN;
    for (int i = mid; i >= left; i--)
    {
        sum += array[i];
        if (sum > max_sum1) max_sum1 = sum;
    }
    sum = 0;
    for (int i = mid + 1; i <= right; i++)
    {
        sum += array[i];
        if (sum > max_sum2) max_sum2 = sum;
    }
    return max_sum1 + max_sum2;
    // return std::max(sum3, (std::max(sum1, sum2)));
};


int find_max_sum(std::vector<int>& array, int left, int right)
{
    if (left == right) return array[left];
    int mid = (left + right) / 2;

    int sum1 = find_max_sum(array, left, mid);
    int sum2 = find_max_sum(array, mid + 1, right);

    int sum3 = middle_sum(array, left, mid, right);

    return std::max(sum3, (std::max(sum1, sum2)));
}

int merge_and_count(std::vector<int>& array, int left, int mid, int right)
{
    const int left_size = mid - left + 1;
    const int right_size = right - mid;
    std::vector<int> left_arr(left_size + 1);
    std::vector<int> right_arr(right_size + 1);
    left_arr[left_size + 1] = INT_MAX;
    right_arr[right_size + 1] = INT_MAX;
    for (int i = 0; i < left_size; i++) left_arr[i] = array[left + i];
    for (int i = 0; i < right_size; i++) right_arr[i] = array[mid + 1 + i];

    int L = 0, R = 0;
    int inv_count = 0;
    for (int i = left; i <= right; i++)
    {
        if (left_arr[L] > right_arr[R])
        {
            array[i] = right_arr[R++];
            inv_count += left_size - i;
        }
        else array[i] = left_arr[L++];
    }
}

int count_inversion(std::vector<int>& array, int left, int right)
{
    if (left == right) return 0;
    int mid = (left + right) / 2;
    int inv_left = count_inversion(array, left, mid);
    int inv_right = count_inversion(array, mid + 1, right);
    int inv_merge = merge_and_count(array, left, mid, right);
    return inv_left + inv_right + inv_merge;
}


int count_num(std::vector<int>& array, int value)
{
    int left = 0, right = static_cast<int>(array.size() - 1);
    auto find_bound = [value, &array](this auto&& self, int left, int right, bool want_first)-> int
    {
        if (left > right) return -1;
        int mid = (left + right) / 2;
        if (array[mid] > value) return self(left, mid - 1, want_first);
        if (array[mid] < value) return self(mid + 1, right, want_first);

        int current = want_first
                          ? self(left, mid - 1, true)
                          : self(mid + 1, right, false);

        return current != -1 ? current : mid;
    };

    int min_idx = find_bound(left, right, true);
    if (min_idx == -1) return 0;
    int max_idx = find_bound(min_idx, right, false);
    return max_idx - min_idx + 1;
}


struct Incident
{
    int code;
    int criticality;
    int affected_devices;
    int detection_time;
};

int find_most_critical_index(struct Incident*& array, int left, int right)
{
    auto has_higher_priority = [](const Incident& a, const Incident& b)-> bool
    {
        if (a.criticality != b.criticality)
            return a.criticality > b.criticality;
        if (a.affected_devices != b.affected_devices)
            return a.affected_devices > b.affected_devices;
        if (a.detection_time != b.detection_time)
            return a.detection_time < b.detection_time;
        return a.code < b.code;
    };

    if (left == right or has_higher_priority(array[left], array[right]))
        return left;

    int mid = (left + right) / 2;

    if (has_higher_priority(array[mid + 1], array[mid])) return mid + 1;

    return has_higher_priority(array[left], array[mid])
               ? find_most_critical_index(array, mid + 1, right)
               : find_most_critical_index(array, left, mid);
}

struct Satellite
{
    char id;
    int distance;
    int deterioration;
    int priority_index;
};

void sort_by_distance(std::vector<struct Satellite>& array, int left, int right)
{
    if (left == right) return;
    auto merge = [&array](int left, int mid, int right)-> void
    {
        int left_size = mid - left + 1;
        int right_size = right - mid;
        std::vector<struct Satellite> left_array(left_size + 1);
        std::vector<struct Satellite> right_array(right_size + 1);
        left_array[left_size].distance = right_array[right_size].distance = INT_MAX;

        for (int i = 0; i < left_size; i++) left_array[i] = array[left + i];
        for (int i = 0; i < right_size; i++) right_array[i] = array[mid + 1 + i];

        int L = 0, R = 0;
        for (int i = left; i <= right; i++)
        {
            array[i] = left_array[L].distance < right_array[R].distance ? left_array[L++] : right_array[R++];
        }
    };
    int mid = (left + right) / 2;
    sort_by_distance(array, left, mid);
    sort_by_distance(array, mid + 1, right);
    merge(left, mid, right);
}

void count_dominating_satellites(std::vector<struct Satellite>& array, int left, int right)
{
    if (left == right) return;
    auto merge = [&array](int left, int mid, int right)-> void
    {
        int left_size = mid - left + 1;
        int right_size = right - mid;
        std::vector<struct Satellite> left_array(left_size + 1);
        std::vector<struct Satellite> right_array(right_size + 1);
        left_array[left_size].deterioration = right_array[right_size].deterioration = INT_MAX;

        for (int i = 0; i < left_size; i++) left_array[i] = array[left + i];
        for (int i = 0; i < right_size; i++) right_array[i] = array[mid + 1 + i];

        int L = 0, R = 0;
        int priority_count = 0;
        for (int i = left; i <= right; i++)
        {
            if (left_array[L].deterioration < right_array[R].deterioration)
            {
                priority_count++;
                array[i] = left_array[L++];
            }
            else
            {
                right_array[R].priority_index += priority_count;
                array[i] = right_array[R++];
            }
        }
    };
    int mid = (left + right) / 2;
    count_dominating_satellites(array, left, mid);
    count_dominating_satellites(array, mid + 1, right);
    merge(left, mid, right);
}


struct PacketLog
{
    int timestamp;
    int mbps;
};

void find_higher_traffic()
{
    std::vector<struct PacketLog> logs{
        {1001, 12},
        {1002, 25},
        {1003, 48},
        {1004, 60},
        {1005, 41},
        {1006, 19}
    };
    int left = 0, right = logs.size() - 1;

    auto search_higher_traffic = [&logs](this auto&& self, int left, int right)-> int
    {
        if (left == right) return left;
        int mid = (left + right) / 2;
        return logs[mid].mbps < logs[mid + 1].mbps ? self(mid + 1, right) : self(left, mid);
    };
    int higher = search_higher_traffic(left, right);
    std::cout << logs[higher].timestamp << ", " << logs[higher].mbps << std::endl;
}

void find_number_into_rotate_array(int value)
{
    std::vector<int> array{18, 18, 25, 10, 10, 14, 18};
    auto modify_bsearch = [&](this auto&& self, int left, int right)-> bool
    {
        if (left > right) return false;

        int mid = (left + right) / 2;

        if (array[mid] == value) return true;

        if (array[left] == array[mid] and array[mid] == array[right])
            return self(left + 1, right - 1);

        if (array[left] <= array[mid])
            return array[mid] > value and value >= array[left]
                       ? self(left, mid - 1)
                       : self(mid + 1, right);

        return array[mid] < value and value <= array[right]
                   ? self(mid + 1, right)
                   : self(left, mid - 1);
    };
    std::cout << modify_bsearch(0, array.size() - 1);
}

struct Process
{
    int pid;
    int priority;
    int blocked_count;
};

void show_processes()
{
    std::vector<Process> processes = {
        {301, 90, 0},
        {302, 75, 0},
        {303, 60, 0},
        {304, 40, 0},
        {305, 25, 0},
        {306, 5, 0}
    };
    auto merge_and_count = [&](int left, int mid, int right)-> void
    {
        int left_size = mid - left + 1;
        int right_size = right - mid;
        std::vector<Process> left_array(left_size + 1);
        std::vector<Process> right_array(right_size + 1);
        left_array[left_size].priority = right_array[right_size].priority = INT_MAX;

        for (int i = 0; i < left_size; i++) left_array[i] = processes[left + i];
        for (int i = 0; i < right_size; i++) right_array[i] = processes[mid + 1 + i];
        int L = 0, R = 0;
        int blocked_count = 0;
        for (int i = left; i <= right; i++)
        {
            if (left_array[L].priority > right_array[R].priority)
            {
                blocked_count++;
                processes[i] = right_array[R++];
            }
            else
            {
                left_array[L].blocked_count += blocked_count;
                processes[i] = left_array[L++];
            }
        }
    };
    auto merge_sort = [&](this auto&& self, int left, int right)-> void
    {
        if (left >= right) return;
        int mid = (left + right) / 2;
        self(left, mid);
        self(mid + 1, right);
        merge_and_count(left, mid, right);
    };

    merge_sort(0, processes.size() - 1);
    for (auto it: processes)
    {
        std::cout << it.pid << ", " << it.priority << ", " << it.blocked_count << std::endl;
    }
}

void count_critical_latencies()
{
    std::vector<int> latencies = {25, 10, 12, 5, 6};
    auto merge_and_count = [&](int left, int mid, int right)-> int
    {
        int left_size = mid - left + 1;
        int right_size = right - mid;
        std::vector<int> left_array(left_size + 1);
        std::vector<int> right_array(right_size + 1);
        left_array[left_size] = right_array[right_size] = INT_MAX;

        for (int i = 0; i < left_size; i++) left_array[i] = latencies[left + i];
        for (int i = 0; i < right_size; i++) right_array[i] = latencies[mid + 1 + i];

        int R = 0;
        int counter = 0;
        long long multiplier = 2;
        for (int L = 0; L < left_size; L++)
        {
            while (R < right_size and left_array[L] > multiplier * right_array[R]) R++;
            counter += R;
        }

        int L = 0;
        R = 0;

        for (int i = left; i <= right; i++)
        {
            latencies[i] = left_array[L] > right_array[R]
                               ? right_array[R++]
                               : left_array[L++];
        }

        return counter;
    };

    auto merge_sort = [&](this auto&& self, int left, int right)-> int
    {
        if (left == right) return 0;
        int mid = (left + right) / 2;
        int left_count = self(left, mid);
        int right_count = self(mid + 1, right);
        return left_count + right_count + merge_and_count(left, mid, right);
    };

    std::cout << merge_sort(0, latencies.size() - 1);
}

// critical latency

int main()
{
    count_critical_latencies();


    // std::queue<int> queue;
    // for (auto i: {1, 2, 6, 1, 54, 15, 23, 41}) queue.push(i);
    // reverse_kth_elements(queue, 5);
    // for (auto i: {'a', 'a', 'b', 'c', 'c', 'c', 'a', 'a'}) queue.push(i);
    // remove_consecutive_duplicates(queue);
    // generate_binary_sequence(10);

    std::vector<int> array{1, 2, 2, 2, 5};
    // std::cout << count_number(array, 0, array.size() - 1, 10);
    // std::cout << find_unique_element(array, 0, array.size() - 1);
    // std::cout << find_max_sum(array, 0, array.size() - 1) << '\n';
    // std::cout << count_num(array, 2) << std::endl;

    // std::vector<struct Satellite> satellites = {
    //     {'A', 1, 1, 0},
    //     {'B', 3, 3, 0},
    //     {'C', 2, 4, 0},
    //     {'D', 4, 5, 0},
    //     {'E', 5, 2, 0}
    // };
    //
    // sort_by_distance(satellites, 0, satellites.size() - 1);
    // count_dominating_satellites(satellites, 0, satellites.size() - 1);
    //
    //
    // std::cout << std::left << std::setw(12) << "Satelite"
    //         << std::setw(14) << "Distancia"
    //         << std::setw(14) << "Deterioro"
    //         << "Indice de priorizacion\n";
    //
    // for (auto it: satellites)
    // {
    //     std::cout << std::left << std::setw(12) << it.id
    //             << std::setw(14) << it.distance
    //             << std::setw(14) << it.deterioration
    //             << it.priority_index << '\n';
    // }
    // find_higher_traffic();
    // find_number_into_rotate_array(25);
    // show_processes();
    return 0;
}
