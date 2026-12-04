//
// Created by zincronit on 12/3/26.
//

template<typename T>
struct Tree
{
    struct Node
    {
        T data;
        Node* left;
        Node* right;
        Node(T data) : data(data), left(nullptr), right(nullptr) {};
    };

    Node* root;
    Tree() : root(nullptr) {};

    void insert(const T& data)
    {
        auto insert_recursive = [&](this auto&& self, Node*& node)-> void
        {
            if (node == nullptr)
            {
                node = new Node(data);
                return;
            }
            if (data < node->data) self(node->left);
            else if (data > node->data) self(node->right);
        };
        insert_recursive(root);
    };

    void destroy_recursive(Node* node)
    {
        if (node == nullptr) return;
        destroy_recursive(node->left);
        destroy_recursive(node->right);
        delete node;
    }

    void destroy()
    {
        if (root == nullptr) return;

        destroy_recursive(root);
    }

    void trim_bst(const T& min_value, const T& max_value)
    {
        if (root == nullptr) return;
        auto delete_out_of_range = [&](this auto&& self, Node* node, T data, bool is_min_value)-> void
        {
            if (is_min_value)
            {
                if (data == node->data) destroy_recursive(node);
                data < node->data ? self(node->left, true) : self(node->right, true);
            }
            else
            {
                if (data == node->data) destroy_recursive(node);
                data > node->data ? self(node->right, false) : self(node->left, false);
            }
        };
    };
};

int main()
{
    return 0;
}
