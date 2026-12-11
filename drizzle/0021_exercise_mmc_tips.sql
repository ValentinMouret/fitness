update exercises as e
   set mmc_instructions = v.mmc_instructions
     , updated_at       = now()
  from (values
         ('Ab Wheel', 'bodyweight', 'Ribs down toward hips, tailbone tucked, so your abs stay braced the whole way. Roll out only as far as you can keep your lower back flat, then pull the wheel back by crunching your abs, not by pulling with your arms.')
       , ('Cable Fly', 'cable', 'Keep a slight bend in the elbows and think of hugging a big tree. Let the pecs stretch as your arms open, then bring the chest together, not the hands. Squeeze at the front without shrugging.')
       , ('Cable Lat Pulldown', 'cable', 'Think of your hands as hooks and pull with the elbows, driving them down toward your hips. Keep your torso steady and feel the lats squeeze at the bottom. Let the bar rise slowly until the lats stretch fully.')
       , ('Cable Lateral Raise', 'cable', 'Lead with the elbow, as if pouring a jug out to the side. Keep the shoulder down and away from your ear, and feel the side delt do the lifting. Lower slowly so the cable never goes slack at the bottom.')
       , ('Cable Row', 'cable', 'Pull with the elbows, not the hands, driving them back along your sides. Let the shoulder blades stretch forward at the start, then squeeze the lats and upper back at the end. Keep your torso still, with no rocking.')
       , ('Dumbbell Lateral Raise', 'dumbbells', 'Lead with the elbows and imagine pouring water out of a jug at the top. Keep the shoulders down, no swinging, and feel the side delts burn. Lower slowly rather than letting the weights drop.')
       , ('Dumbbell Romanian Deadlift', 'dumbbells', 'Push your hips straight back as if closing a car door with them, keeping a soft knee bend. Feel the hamstrings stretch as the dumbbells slide down your legs. Stand up by driving the hips forward and squeezing the glutes and hamstrings.')
       , ('Dumbbell Split Squat', 'dumbbells', 'Stay upright and drop straight down, letting the front knee travel forward over the toes. Feel the front quad stretch at the bottom. Push through the whole front foot and squeeze the quad as you rise.')
       , ('Incline Dumbbell Press', 'dumbbells', 'Press up and slightly in, thinking about bringing the upper chest toward the middle. Keep your shoulder blades pulled back and down. Lower slowly until you feel the pecs stretch, then squeeze at the top.')
       , ('Kickstand Dumbbell Romanian Deadlift', 'dumbbells', 'Keep most of your weight on the front leg, with the back foot only lightly helping for balance. Push the hips back and feel the front hamstring stretch as the dumbbells lower. Drive the hips forward to stand, squeezing the hamstring and glute.')
       , ('Leg Extension', 'machine', 'Think of straightening the knee by squeezing the quads, not kicking the weight up. Pause briefly at the top to feel the contraction. Lower slowly and keep control all the way down, with no bouncing at the bottom.')
       , ('Leg Press', 'machine', 'Lower under control until you feel the quads stretch deeply, keeping your hips and lower back flat on the seat. Press the floor away through the whole foot and squeeze the quads. Stop just short of locking out the knees.')
       , ('Lying Leg Curl', 'machine', 'Keep your hips pressed into the pad and curl the heels toward your glutes by squeezing the hamstrings. Don''t let the hips lift. Lower slowly to feel the hamstrings stretch at the bottom, with no bouncing.')
       , ('Overhead Cable Triceps Extension', 'cable', 'Keep your elbows pointing forward and close to your head. Feel the triceps stretch deeply as the rope goes behind you. Straighten the elbows by squeezing the triceps, and keep the upper arms still.')
       , ('Pec Deck (Machine Fly)', 'machine', 'Think of hugging something with your chest rather than pushing with your hands. Keep your shoulders down and back against the pad. Feel the pecs stretch as the arms open, then squeeze them together in front.')
       , ('Pull-ups', 'bodyweight', 'Start by pulling your shoulder blades down, then drive your elbows toward your hips, with your hands as hooks. Feel the lats squeeze as your chest rises. Lower slowly until the lats are fully stretched.')
       , ('Push-ups', 'bodyweight', 'Keep your body in a straight line and elbows at about 45 degrees. Lower slowly until you feel the pecs stretch, then press the floor away and imagine squeezing your hands toward each other to bring the chest together.')
       , ('Reverse Crunch', 'bodyweight', 'Curl your pelvis up toward your ribs by squeezing the abs, instead of swinging your legs. Lift the hips slightly off the floor, then lower slowly, keeping the abs tight and avoiding momentum.')
       , ('Seated Calf Raise', 'machine', 'Lower the heels as far as you can to feel the calves stretch, and pause there for a moment. Then press up through the ball of your foot and squeeze hard at the top. Move slowly, with no bouncing.')
       , ('Seated Leg Curl', 'machine', 'Pull your heels down and back by squeezing the hamstrings, keeping your hips pressed into the seat. Hold the squeeze briefly. Let the legs return slowly until you feel a strong hamstring stretch, and avoid letting the weight stack bounce.')
       , ('Single-Leg Standing Calf Raise', 'bodyweight', 'Lower the heel slowly until you feel a deep calf stretch, and pause there. Then rise onto the ball of your big toe, without rolling outward, and squeeze the calf at the top. Use a light fingertip touch for balance only.')
       ) as v (name, type, mmc_instructions)
 where e.name = v.name
   and e.type = v.type::exercise_type
   and e.deleted_at is null;
