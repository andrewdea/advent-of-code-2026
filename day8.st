"
THOUGHTS AND LESSONS LEARNED:

On the problem/algorithm:
I'm fairly certain there's a simple trick to derive the solution from the
initial string without having to compute all the intermediate transformations.
This quick throwaway program demonstrates the more 'brute force' approach.

On Smalltalk (Squeak):
Some things I truly appreciate about Smalltalk:
 - 'everything is an object' actually reduces the OOP overhead: there's no
 need to figure out which Class to extend or the inheritance tree or anything.
 If the problem statement is best solved by a block, I can simply define the
 block (which in other languages might be called a procedure or a function), and
 that block is automatically an object. I can pass values to it and get the
 result I want. Since I'm not dealing with state or pairing data to behavior,
 that's as much object-orientation I need for the problem.
 - fairly easy to inspect anything, debug things on the fly, try things out, and
 generally build the solution in a very iterative / interactive / 'live' way.
 - the source-code for everything is easily accessible (related to the point
 above, but important to stress on its own, as the two work great together).

Some things I'm chafing against:
 - the inspection / debugging model is quite different from most contemporary
 tools, which in many ways have grown to offer similar levels of introspection
 for most languages. This means that to get an ease-of-debugging experience
 comparable to, say, Python, I have to fight against many habits and learn anew
 how to do many simple things. As an example:
 - Workspace & Transcript vs REPL: a REPL setup actually makes it easier to keep
 track of what has worked and how, and what is the result of any expression. I
 wish the Workspace allowed for a more 'literate' and formatted programming
 style, showing the result of expressions in a clear way and making it easy for
 the programmer to add notes (with clear formatting showing they are not code).
 - not clear integration with everything else: even just saving code to a file
 seems like a bit of an anti-pattern in Smalltalk, which is great for the
 internal coherence and consistency of the system, but makes for bad integration
 with other tools.
"

findPassword := [ :seed :passwordStart :passwordLength |
step := 1.
sequence := seed.
[sequence size < (passwordStart + passwordLength)] whileTrue:
[
	"Transcript showln: step"
	"Transcript showln: sequence"
	sequence := (sequence, (sequence copyFrom: step to: step * 2 - 1) reverse).
        step := step + 1.
	].
sequence copyFrom: passwordStart to: passwordStart + passwordLength - 1.
].

testResult := findPassword value: 'abcde' value: 60 value: 8.
firstStarResult := findPassword value: 'mqgvswdt' value: 1243 value: 16.

"this would work in theory but it's quite expensive and slow!!"
offset := 100000000000000.
findPasswordSecondStar := [ :seed :passwordStart :passwordLength |
	findPassword value: seed value: (passwordStart + offset) value: passwordLength].