// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

contract TaskManager {
    
    // Struct
    struct Task {
        string title;
        bool completed;
        uint256 createdAt;
    }

    // Storage
    mapping(address => Task[]) public userTasks;

    // Evemts
    event TaskCreated(address indexed user, uint256 index, string title);
    event TaskUpdated(address indexed user, uint256 index, string title);
    event TaskDeleted(address indexed user, uint256 index);

    // Modifier
    modifier validIndex(uint256 index) {
        require(index < userTasks[msg.sender].length, "Invalid index");
        _;
    }

    // Create (calldata → memory → storage)
    function createTask(string calldata _title) external {
        Task memory newTask = Task({
            title: _title,
            completed: false,
            createdAt: block.timestamp
       });

        userTasks[msg.sender].push(newTask);

        emit TaskCreated(msg.sender, userTasks[msg.sender].length - 1, _title); 
    }

    // Update (storage reference)
    function updateTask(uint256 _index, string calldata newTitle) external validIndex(_index) {
        Task storage task = userTasks[msg.sender][_index];
        task.title = newTitle;

        emit TaskUpdated(msg.sender, _index, newTitle);
    }

    // Toggle complete (storage)
    function toggleTask(uint256 _index) external validIndex(_index) {
        Task storage task = userTasks[msg.sender][_index];
        task.completed = !task.completed;
    }

    // Delete (swap & pop)
    function deleteTask(uint256 _index) external validIndex(_index) {
        uint256 lastIndex = userTasks[msg.sender].length - 1;

        userTasks[msg.sender][_index] = userTasks[msg.sender][lastIndex];
        userTasks[msg.sender].pop();

        emit TaskDeleted(msg.sender, _index);
    }

    // Get one (storage → memory return)
    function getTask(uint256 _index) external view validIndex(_index) returns (string memory, bool, uint256) {
        Task storage task = userTasks[msg.sender][_index];
        return (task.title, task.completed, task.createdAt);
    }

    // Count
        function getTaskCount() external view returns (uint256) {
        return userTasks[msg.sender].length;
    }
}
