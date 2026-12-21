# Uncanny Cat Golf TAS Brute-Forcer

A brute-forcer for the game [Uncanny Cat Golf](https://slappyhappy2000.itch.io/uncanny-cat-golf) to quickly simulate TASes and search for optimal solutions.

Made to be compatible with [Joey's TAS Tools](https://github.com/JoeyHughes1/UCG-Joeys-Tas-Tools)

Made from Uncanny Cat Golf v1.0.3b.

## How to Use

You will primarily interface with the Brute Forcer through a Godot editor, there is no built-in UI for setting up searches, you gotta edit the code directly yourself. Coding knowledge is probably needed. UCG v1.0.3b uses Godot 4.4.1, so use that to open the brute forcer project.

The brute forcer has no GUI, and it does not create, read, or alter any files on disk. All the output from the brute forcer is outputted to the command line (in the Godot editor, the 'Output' panel). Essentially all through `print` statements.

For running the brute forcer, it is possible to run it through the Godot UI, and this can be useful if you want or need to see what's going on (e.g. for debugging). However, most of the time when you are running a search, you should do it from a command line. For me on Windows, I open Windows Powershell and run the command `godot --headless` from the project folder. The `headless` argument means it will run without a window, which speeds things up, since the brute forcer has no GUI anyway.

In terms of compatibility, I've only run it with no modifiers, on the standard worlds 0 through 5. World P, example levels, modifiers, I haven't looked into them so I don't know if they work or not.

In order to get a search running well on your machine, you'll need to understand how it works first.

### How the Brute Forcer works

When you run the brute forcer (from the command line, or from the godot UI), it will run the normal UCG code for loading the game first thing no matter what. As part of this, the game instantiates its normal Master scene. This scene has been edited to create an instance of the `brute_forcer.tscn` scene, which creates a `entry.gd` node, a `tas_player.gd` node, and a `main.gd` node. All of the brute-forcer-specific scenes and scripts are defined in `assetsNEW/scenes/brute_forcer/`. Once the game has finished loading, it calls out to the `entrypoint` function in the instantiated `entry.gd`. This is the entrypoint of the brute forcer, and where things become different from normal UCG.

In general, the main loop of the brute forcer is that it does some stuff, then it simulates a bunch of tases, then it does some more stuff, simulates a bunch more tases, etc. The simulation step takes up like 99.9% of the time and computation. In order to make the TAS simulation as fast as possible, the brute forcer will spawn other instances of itself to help simulate in parallel. The initial process that you start from the command line is referred to as the 'simulation coordinator' process. This is the process that runs pretty much everything: running search algorithms, generating tases, and putting together batches. But when it comes to actually running the simulations, it uses TCP to coordinate with other processes called 'simulation listener' processes (often referred to as 'workers' or 'worker processes'). These processes only do simulations, nothing else. They sit and wait for the coordinator to send them a batch, when they receive one they begin simulating, and when they finish simulating they send over the results back to the coordinator.

The nice thing about this is that since the listeners are all separate processes, they can run in parallel. If your CPU has 8 cores, then you can essentially run 8 listeners at once, all doing simulations, and effectively do simulations 8x faster.

The coordinator and the listeners all run from the same godot project, and are differentiated by user command line arguments. If you wanted to run a listener yourself, you could run it using `godot --headless -- --listen {PORT}`, where `{PORT}` is the port that the coordinator is listening on. See the settings below.

So, in entrypoint, the first thing that happens is it uses the master object to leave the game loader scene, so the game is sitting idle, not running any menus or gameplay or anything. Then, it checks the command line arguments.

If it is running the coordinator, then it will create the listener processes, wait until all of them are finished loading and have connected, then go into the `main` function in `main.gd`. The `main` node has a reference to the TasSimulationCoordinator object through which it will run tas batches. `main.gd` is the, well, _main_ place where you will write your code for searching and such.

If it is running a simulation listener, it does not go into main.gd at all. It creates a TasSimulationListener object and calls .listen() with the port supplied by the command line argument. That is the entrypoing for the listeners.

### Brute forcer settings

Before you run any searches, you have to make sure the brute forcer settings are alright. They are defined in the `brute_force_settings.gd` file.

- `SPEED_MULTIPLIER`: This is how much faster the simulations will run relative to normal game speed. When you are doing real searches, you just want to set this high enough so that the game is running as fast as it possibly can. On my machine, 275 was more than enough, so that is probably fine. Increasing past the point where it's running as fast as it can doesn't do anything. So find that point, go a little past it to be safe, and you shouldn't need to worry about it. If you are debugging or want to actually watch a simulation happen, you can set this to a lower number. 1 is normal speed.
- `SIMULATE_IN_PROCESS`: If this is true, then the simulation coordinator will not actually create any listeners, and all batches will be run within the same process. this is useful for debugging, if you want to watch what is actually being simulated. A common flow is that something goes wrong, so you go into the settings and set this to true and SPEED_MULTIPLIER to 1, then run from the godot editor so you can watch the simulations happening in real time.
- `NUM_WORKER_PROCESSES`: The amount of worker processes that the simulation coordinator expects to have before it will be satisfied and let main.gd run. See below.
- `WORKERS_TO_CREATE`: How many workers the coordinator will actually create on the local machine itself to run simulations. Usually, NUM_WORKER_PROCESSES and WORKERS_TO_CREATE should be the same, but if you wanted to run one of the worker processes yourself (say, for debugging), then you would set NUM_WORKER_PROCESSES to be higher than this, so the coordinator will create its processes, then wait for your listener to be loaded and connect as well.
    - **IMPORTANT NOTE!!!**: You will need to work out what the best value for this is on your machine. If you set this too high, your machine will struggle, unrelated programs could crash, you'll probably run out of RAM. Set up a simple test search, set the number of workers to something low, run it, see how fast it simulated using the command line output, then try increasing the number of workers and repeat until the speed stops increasing.
- `SERVER_PORT`: The port that the coordinator will communicate with the listeners over. You shouldn't need to change from the default unless you have something specific on your machine already using that port. If you run a listener manually, this is the number to supply in the command line argument.

### Running a search

To set up and run the search you want, you will need to edit the code. `main.gd` is where most of the searching logic goes. There are a few existing blocks of code that can be run to do searches in the main function. For a simple search, uncomment just one of them. The `search_for_best` one is the main all-purpose one. No matter which one you pick, you'll need to define three things:

- A basis TAS (`level_tas`), which holds the level ID, and any of the first few shots that you are happy with and don't want to vary at all (e.g. I'm only searching for the best third shot, I don't want to change the first two).
- The TAS Simulation options. This contains several options for the simulation, like how long until you timeout the simulation as a loss, if you want to wait after the last shot at all and how long, if there is a condition where it is an instant loss, things like that. Read through the TasSimulationOptions file for more info.
- An evaluation function (heuristic function). These are defined in `types/EvaluationFunctions.gd` by level ID. Follow the examples of the ones in there. The Player and Level objects and some others have been fitted with helper functions to make these easier to write. A higher score is better.
    - For the built in algorithms in there right now, they don't use or care about the evaluation score for winning runs and score them separately, but the simulations do calculate it, so if you make your own algorithm you could use that if you want.

Most also will need a SearchParameters object, or a list of them. A SearchParameters object defines a range of angles, powers, and delays. This is the space you want to search for the optimal shot within. Usually, the more focused this is the better. When there is a list of these objects, then the first one describes the range for the first shot after all the shots in the basis tas, the second one is the range for the shot after that, etc. The `static_utils/tas_generation.gd` class defines a lot of functions to generate a batch of tases based on these SearchParameters.

#### What does "best" mean?

This is defined entirely by the `is_better_result` function in `main.gd`. As it is currently written, wins always are better than ones that aren't wins. Among two that don't win, the better is determined by the evaluation score (from `EvaluationFunctions.gd`), with some tie breakers. Among winners, that depends on the `wins_prefer_score` const in Main, which you can change. If it's true, then a higher score win is always better. If score tie, then lower time wins. If it's false, then that's flipped, faster time wins and on tie then higher score.

#### search_for_best

The `search_for_best` function is the main all-purpose algorithm. I'll go into a little more deeply what it does, and thus what the AlgorithmOptions object it wants does.

This algorithm assumes a reasonably continuous search space. That meaning, if a certain shot or set of shots is pretty good, then changing the angle or power or delay of that shot by just a little bit will make the result just a little bit worse or a little bit better. If the level you're dealing with is very chaotic (like 4-11, for example) and small changes lead to completely different outcomes, then this algorithm doesn't really work as well.

The first thing it does is generate the batch of TASes described by the SearchParameters list by evenly spacing between the listed minimums and maximums, using the granularities listed in that object. This is the initial broad search.

Then, it sorts for the best results from that initial search, and picks the top few. The amount it picks is the 'maxima' option. It then treats each of these as its own little search and begins "honing" each of them. The goal of this honing is to, for each of the shots, sample around them in the search space for better shots, find a better one (or keep the same if nothing's better), that becomes the new center, then sample around that more precisely, pick the best, sample more precisely around that, so on and so forth, finding better and better shots, until hopefully it has found the nearby shot that is the best, better than all the shots around it. This is a 'local maxima'. The whole idea of the algorithm is to do this for a bunch of different shots, which should each lead to their own local maxima, and hopefully in doing so we get a bunch of opportunities to find the best possible shot (the global maxima). At the very end of the algorithm, it prints out all the local maxima that it found. The best out of those is, hopefully, the best shot possible within the search parameters.

> Of course, there's no guarantee of that, and for complex levels it almost always won't be, unless the output space is unusually continuous. Because it is only sampling the search space at a certain granularity, and we only hone in on so many shots, it is skipping over a lot of possible shots. It's up to you to pick the ranges and granularities based on how continuous/chaotic the level seems to be to minimize the chance that you skip over and miss the actual best shot. The more granular the better, always, but it will take more time to run. And sometimes high granularity isn't necessary to get the right answer (e.g. a very continuous search space). That's the skill to it all.

**The rest of this section goes into more details about honing, and what the honing algorithm options do:** It does this honing in rounds. Each honing round, it will try to improve each of those top few. It does this more and more precisely at the level of angle and power, then at the level of float-precise changes to x and y velocity, until there aren't any nearby shots which are better. At that point we've hopefully landed on a quite good shot, and there are no better shots around it, so it's at least a local maxima. Or, you can set a maximum amount of honing rounds using the honing_rounds option. If it's negative then it goes until everything is a maxima, down to max precision.

> The reason you would want to search for several local maxima like this is because the best shot from the initial search isn't guaranteed to lead upwards to the highest maxima. I've seen plenty of examples where the 12th best from the initial search ends up leading to the overall best shot.

**Honing granularity:** If the initial search, for a certain shot, had an angle range from 80 to 90 degrees with granularity 6, then the step was 2 (it tried shots with angle 80, 82, 84, 86, 88, and 90). When honing that shot, it will then search shots only within a range of angles around it, with radius 2. It searches the space between the shots searched in the initial search. The granularity with which it does this is the honing granularity option. If angle honing granularity is 9 in that scenario and we are honing the shot at angle 86, then it would search between 84 to 88 with granularity 9, evenly spaced. So it would try 84, 84.5, 85, 85.5, 86, 86.5, 87, 87.5, 88. More precise angles than the initial search! It does the same kind of thing for power. Higher honing granularity gives you less of a chance of missing a good shot from sampling too broadly.

> With delay, I treated it a little differently. With honing, you don't set a granularity for delay. You can either set `no_delay` to true, in which case delay is not touched at all during honing, or you set it to false, in which case it is honed in on in a similar way, with a hardcoded granularity of 10, and a minimum step of one. So if `no_delay` is false, then when honing you will always be checking at least the delay right above and below the current shot.

Often, you might search for a range of angles with a set power, or sometimes a range of powers with a set angle (e.g. jump pad). In those cases, the initial search does not try anything other than the set value. But sometimes, it is good to then vary that during the honing process, even if you didn't during the initial search. That is what the default honing radius option controls. There can be a default honing radius for angle or for power (For delay, the default radius is effectively 0 if no_delay is true, and 1 if it isn't). When honing starts, then, if power or angle was constant (had a step of 0, or min=max), the shot being honed would then vary that with the radius being the set default honing radius. If you don't want this, you can set the default radius to 0, so then the algorithm never searches any shots with a different value. This substitution in of the default radii over 0 only happens before the first honing round.

> For example, if I searched max power shots with a range of angles (so did not vary power at all), then my initial search would only look into shots with power 175. But then when honing starts, I might see some better shots that are power 173.8, and it might eventually hone in on a maxima shot with power 174.6324. But it might not necessarily have been worth it to add a small range for power in the initial search, cause that would add a lot of extra tases to search.

So, it will hone in around a shot more and more precisely, up until a point. Eventually you reach a precision issue, where the angle can't change by such a small amount. At that point, the angle radius becomes 0 and stays that way. Once this happens for both power and angle, and delay is either no_delay or delay radius is 1, then you are at the limit. At that point we pull out the secret weapon: float honing.

Values in Vector2 objects in Godot (used for player.velocity) are 32-bit floating point numbers. That means there are only so many possible values. There is indeed a concept of a "next" floating point value. You can go from one value to the one above or below it, and know that there are no possible values that can be represented between those two values. So, you can take an x velocity, for example, and then find the next 15 and previous 15 x velocities. This is essentially varying that x velocity at maximum possible precision. You can do this for both the x and y velocity float values, and essentially search around those x and y velocities at maximum precision. This is what float honing does.

When float honing starts, the delay is locked in and doesn't vary anymore. You can set, in the options, the float honing radius and step. A higher radius checks more values around the x and y velocities. A step of 1 means you don't skip any values and are at maximum precision. You won't skip over anything at all. If you set step to be higher, we skip over some values, so we might miss something better right nearby, but we can search a little wider and maybe catch something better a little farther away.

#### around_until_better

Uses float honing, described above, around the given shot, continually increasing the radius around the given shot until it eventually finds a better one. Can take in a starting radius and a step to use. This does not need SearchParameters. And it does not vary delay.

This is **VERY USEFUL**!! Often you don't want to set the float_honing radius in search_for_best very high, cause you'll be running it on a lot of different maxima. But if you want to focus in on one and check a bigger radius around it, this is the way to do it. When you're focusing on just one, you can search around it pretty fast. I've had a lot of really good results with this. Whenever you get a result you like, it's often a good idea to just run this on it for a few minutes and see if it finds anything better.

On chaotic levels, this is better than search_for_best. You can use search_for_best to find some shots that do what you need them to do and are around the right place, but then use this to actually look around it and find better shots.

#### get_top_random_results

Another option for very chaotic levels, or if you're just feeling lucky. Searches random shots within the given search params. Runs batches of 1000 and just prints the best few so far after each one.

#### Anything else

Feel free to add different kinds of search algorithms yourself. I'm not even too sure that the algorithms I used are the best ones, or even good ones at all. You can edit your definition of is_better_shot, how you generate tases, all of it. This kind of program is necessarily not really one-size-fits-all, since levels and mechanics can be so varied.

### Advice

Read the code!! I've commented everything along the way. There may be some outdated stuff, so trust the code over the comments, but you will get the best understanding if you can trace through the code.

Most of the magic is in the choice of search parameters and the writing of the evaluation function. The rest of the options are just to make sure the search can run in a reasonable time and won't miss any good shots.

If you have an idea in mind, try and find as small of a range for everything as possible. If you think power and angle might need to be varied, but you can get away with not varying one on the initial search and varying it only in honing (with default honing radii), do that, it's way better.

Needing to vary delay a lot is kind of awkward, I just never find very good results with it. Instead of varying delay a lot, I tend to prefer choosing smaller ranges of delay with smaller steps and doing searches on each of those individually. Keeping delay steps as small as possible seems to work pretty well.

Run small (low granularity) searches first before you go for the big one, and look at what it found. Just to make sure the results make some sense, your heuristic function works and isn't cheesable, and test how long the big one will take. You might even find some interesting results and be able to refine your ranges around that.
