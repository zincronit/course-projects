//
// Created by zincronit on 12/4/26.
//
#include <climits>
#include <vector>
#include <iostream>
#include <algorithm>

void find_higher_num()
{
    std::vector<int> array = {3, 8, 15, 24, 42, 1, -1, -5};
    auto func = [&](this auto&& self, int left, int right)-> int
    {
        if (left == right) return left;
        int mid = (left + right) / 2;
        if (array[mid] > array[mid + 1]) return self(left, mid);
        int candidate = self(mid + 1, right);
        return array[candidate] > array[mid] ? candidate : mid;
    };
    std::cout << array[func(0, array.size() - 1)] << std::endl;
}

void count_inversions()
{
    std::vector<int> array = {25, 10, 12, 5, 6};
    auto merge_and_count = [&](int left, int mid, int right)-> int
    {
        int left_size = mid - left + 1;
        int right_size = right - mid;
        std::vector<int> left_arr(left_size + 1);
        std::vector<int> right_arr(right_size + 1);
        left_arr[left_size] = right_arr[right_size] = INT_MAX;

        for (int i = 0; i < left_size; i++) left_arr[i] = array[left + i];
        for (int i = 0; i < right_size; i++) right_arr[i] = array[mid + 1 + i];

        int R = 0, count = 0;
        // int multiplier = 2;
        for (int i = 0; i < left_size; i++)
        {
            while (R < right_size and left_arr[i] > 2 * right_arr[R]) R++;
            count += R;
        }

        int L = 0;
        R = 0;
        for (int i = left; i <= right; i++)
            array[i] = left_arr[L] < right_arr[R] ? left_arr[L++] : right_arr[R++];

        return count;
    };
    auto merge_sort = [&](this auto&& self, int left, int right)-> int
    {
        if (left == right) return 0;
        int mid = (left + right) / 2;
        int left_count = self(left, mid);
        int right_count = self(mid + 1, right);
        return merge_and_count(left, mid, right) + left_count + right_count;
    };

    std::cout << merge_sort(0, array.size() - 1);
}


struct Tree
{
    struct Node
    {
        int data;
        int height{1};
        Node *left{nullptr}, *right{nullptr};
        Node(int data) : data(data) {};
    };

    Node* root;
    Tree() : root(nullptr) {};

    int get_height(Node* node)
    {
        return node == nullptr ? 0 : node->height;
    }

    void update_height(Node*& node)
    {
        if (node == nullptr) return;
        int left_height = get_height(node->left);
        int right_height = get_height(node->right);
        node->height = std::max(left_height, right_height) + 1;
    };

    int get_balance_factor(Node* node)
    {
        return node != nullptr
                   ? get_height(node->left) - get_height(node->right)
                   : 0;
    }

    void rotate_right(Node*& z)
    {
        Node* y = z->left;
        z->left = y->right;
        y->right = z;
        update_height(z);
        update_height(y);
        z = y;
    }

    void rotate_left(Node*& z)
    {
        Node* y = z->right;
        z->right = y->left;
        y->left = z;
        update_height(z);
        update_height(y);
        z = y;
    }

    void rebalance(Node*& node)
    {
        update_height(node);
        int bf = get_balance_factor(node);

        if (bf > 1)
        {
            if (get_balance_factor(node->left) < 0)
                rotate_left(node->left);
            rotate_right(node);
        }
        if (bf < -1)
        {
            if (get_balance_factor(node->right) > 0)
                rotate_right(node->right);
            rotate_left(node);
        }
    }

    int find_lower(Node* node)
    {
        if (node->left == nullptr) return node->data;
        return find_lower(node->left);
    }

    void insert(int data)
    {
        auto insert_AVL = [&](this auto&& self, Node*& node)-> void
        {
            if (node == nullptr)
            {
                node = new Node(data);
                return;
            }
            if (data < node->data) self(node->left);
            else if (data > node->data) self(node->right);
            else { return; }

            rebalance(node);
        };
        insert_AVL(root);
    }

    void destroy_node(int data)
    {
        if (root == nullptr) return;
        auto destroy_recursive = [&](this auto&& self, Node*& node, int value)-> void
        {
            if (node == nullptr) return;
            if (value < node->data) self(node->left, value);
            else if (value > node->data) self(node->right, value);
            else
            {
                if (node->left == nullptr or node->right == nullptr)
                {
                    Node* temp = node->left != nullptr ? node->left : node->right;
                    delete node;
                    node = temp;
                    return;
                }
                int candidate = find_lower(node->right);
                node->data = candidate;
                self(node->right, candidate);
            }
            rebalance(node);
        };
        destroy_recursive(root, data);
    }
};

int main()
{
    // find_higher_num();
    count_inversions();
    return 0;
}
