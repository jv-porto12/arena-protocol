--- Arena Protocol ---

***YOUTUBE LINK FOR VIDEO REPORT***:
https://youtu.be/ESH_DB93Ozk

Course: INFR 3110U Game Engine Design
Engine: Godot 4.7.2
Language: GD Script
Project Type: Individual, 2D Arena Game prototype
Developer: John-Vincent Porto
Student ID: 100971747
Role: Solo Dev; everything


--- Project Overview ---

Arena Protocol is a top-down, 2D survival shooter


--- Controls ---

W/A/S/D - Movement
Space - Place beacon
Z - Undo previous beacon
Y - Redo previously undone beacon
Left Click - Shoot
Escape - Quit


--- Singleton Pattern - GameManager ---

The Singleton pattern is implemented using Godot's Autoload system. The GameManager.gd script is registered as an Autoload, creating a single globally accessible manager responsible for shared game data.
Currently, the GameManager manages the player's score. When an enemy collides with the player, it calls GameManager.add_score(). The manager updates the score and emits a score_changed signal. The Main scene receives the signal and updates the HUD.

Diagram is in Diagrams folder and titled "Singleton Diagram"


--- Factory Pattern - EnemyFactory ---

The Factory pattern is used to centralize enemy creation and configuration. The EnemyFactory.gd script contains a create_enemy() method that receives an enemy type and spawn position.
The factory instantiates the base enemy scene and configures its properties using a match statement. Three enemy configurations are currently supported: Normal, Fast, and Tank.
Each type receives different movement speed, score value, and color

Just like the Singleton, the Diagram is in Diagrams folder, but is titled "Factory Diagram" instead.


--- Command Pattern - Beacon Placement --- 

The Command pattern is used to implement reversible beacon placement. The implementation consists of three scripts:

GameCommand.gd, Defines the base command interface, including execute() and undo() methods.
PlaceBeaconCommand.gd, Implements beacon creation and removal. Each command stores the location where its beacon should be placed.
CommandManager.gd, Executes commands and manages two history stacks: an undo stack and a redo stack.

Execution Flow:
When the player presses Space:
Main creates a PlaceBeaconCommand.
The command receives the target position and beacon container.
CommandManager executes the command.
The command creates the beacon.
The command is stored in the undo stack.
The redo stack is cleared.
When the player presses Z, CommandManager removes the latest command from the undo stack, calls its undo() method, and moves it to the redo stack.
When the player presses Y, the most recently undone command is executed again and returned to the undo stack.

Diagram is in the diagram folder and titled "Command Diagram"


--- Custom Plugin - WaveSpawner ---

Arena Protocol includes a custom GDScript-based Godot editor plugin named Arena Wave Spawner. The plugin uses Godot's EditorPlugin interface to register a reusable WaveSpawner node.
The WaveSpawner system handles enemy creation requests, spawn intervals, and progressively increasing difficulty. The node exposes configurable Inspector properties, including:
Starting spawn interval
Minimum spawn interval
Difficulty step
Number of enemies spawned before difficulty increases
Spawn area

Technical Classification: WaveSpawner is a custom GDScript editor plugin, not a native compiled DLL or GDExtension.


--- Project Management and Progression ---

The initial development phase focused on establishing the playable prototype and implementing the required design patterns.

The October 29 checkpoint includes working implementations of Singleton, Factory, Command, and the WaveSpawner editor plugin.

The project is maintained through Git and GitHub, with a standalone Windows build available through GitHub Releases.


--- Object Pooling - EnemyPool ---

EnemyPool separates collections for the Normal, Fast, and Tank enemy types.
When WaveSpawner requests an enemy, EnemyPool checks whether an inactive instance is available.
If an instance is available, it is reactivated and repositioned. Otherwise, EnemyFactory creates another enemy.
Defeated enemies are deactivated and returned to the pool when pooling is enabled.

*Dynamic Pooling Improvement*

The initial implementation pre-created 30 enemies of each type, resulting in 90 instances allocated at startup.
The final implementation uses dynamic allocation:
	
The pool starts with zero pre-created enemies.
Enemies are created when requested.
Defeated enemies can be reused.
A configurable limit controls how many inactive enemies of each type are retained.
Surplus inactive enemies are deleted when the cache is full.
This reduces unnecessary initial allocations and prevents the inactive cache from growing without limit.

Diagram is in the diagram folder and titled "Dynamic Pooling"


--- Observer - Gameplay Events ---

The Observer pattern is implemented through Godot's signal system.
GameManager publishes events when the score changes, an enemy is defeated, or a milestone is reached.
Main.gd listens for these signals and updates the HUD.
Player health also uses signals so the health bar reacts to damage and healing.
This separates gameplay systems from interface presentation and makes it easier to add new event listeners.

Diagram is in the diagram folder and titled "Observer"


--- State - Enemy AI ---

Enemy behaviour is implemented using separate state classes derived from a shared EnemyState base class.

The three states are:
Idle: Waits until the player enters detection range.
Chase: Moves toward the player.
Attack: Performs melee attacks when the player is close enough.

Enemy.gd stores the current state and delegates updates to it.
State transitions occur when the player's distance from the enemy satisfies the relevant conditions.
When a pooled enemy is reactivated, its state resets to Idle.
Separating behaviours into state classes makes enemy AI easier to maintain and extend.

Diagram is in the diagram folder and titled "State Pattern"


--- Development Contributions ---

Developer: John-Vincent (JV) Porto
Student ID: 100971747
Role: Solo developer
Team contribution: 100%

Development responsibilities include:
Project setup and scene configuration
Design-pattern integration
Gameplay scripting and system configuration
Testing and debugging
Enemy appearance customization
Custom plugin integration and configuration
Repository management
Windows export and release verification
Documentation and presentation


--- Final Performance Evaluation ---

The final profiling tests compared enemy spawning without Object Pooling against the updated dynamic pooling implementation.
The dynamic pool creates enemies when needed and retains a configurable number of inactive instances for reuse, rather than preallocating 90 enemies at startup.
Both implementations were tested under the same benchmark settings using Godot's built-in Profiler and Monitors.
The results were evaluated using frame time, FPS, memory usage, and node count.
The purpose of dynamic pooling is to reduce unnecessary preallocation while retaining reusable enemy instances. Although consistent frame-time improvements are not guaranteed, the implementation provides more control over resource usage and allows the inactive cache to adapt to gameplay demand.

Relevant Screenshots are included in the Screenshots folder.


--- Improvements Since the Previous Checkpoint ---

The final version makes several improvements to the original implementation:
Added a complete survival gameplay loop with player health, combat, enemy defeats, Game Over, and restart.
Expanded EnemyFactory with combat-related configurations.
Improved the Command system by giving beacons healing functionality.
Expanded WaveSpawner to support player-relative spawning.
Added Object Pooling, Observer, and State design patterns.
Improved Object Pooling from static preallocation to dynamic allocation with configurable inactive cache limits.

Since the project is completed individually, no group task distribution was required. The solo approach was selected to keep the prototype's scope manageable and maintain direct responsibility for integrating and testing its systems.

--- Installation and Execution ---

Standalone Windows Build:
Open the repository's GitHub Releases section.
Download ArenaProtocolFinal.zip.
Extract the archive.
Launch ArenaProtocol.exe.

Source Project:
Clone or download the repository.
Open Godot 4.
Import the project using its project.godot file.
Confirm that the Arena Wave Spawner plugin is enabled.
Run the Main scene using F5.


--- Generative AI Disclosure ---

ChatGPT was used as a development assistant during the project.

AI assistance included:
Brainstorming the project concept and scope
Recommending suitable design-pattern implementations
Generating initial GDScript examples
Assisting with debugging

AI Citation: OpenAI. (2026). ChatGPT [Large language model]. https://chatgpt.com/
Used for interactive development assistance during October 27–29, 2026.


--- Third-Party Resources ---

The project uses Godot Engine and its built-in APIs.

The WaveSpawner plugin was developed using Godot's editor extension API and is not a downloaded third-party plugin.
