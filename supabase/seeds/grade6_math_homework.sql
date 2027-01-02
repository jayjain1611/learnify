-- Seed data for Learnify Mathematics Grade 6 after the curriculum and homework schema migrations.
-- This content is inserted as Draft. This script does not publish curricula, lessons, or homework.
with input(lesson_title,difficulty_band,task_type,response_type,prompt_text,marks,answer_text,worked_solution) as (
 values
('Seeing ratios in pictures and recipes','foundation','concept_recall','short_answer','A basket has 2 red apples and 3 green apples. Write the ratio of red apples to green apples in simplest form.',1,'2:3','The requested order is red to green, so the ratio is 2:3. It is already in simplest form.'),
('Seeing ratios in pictures and recipes','foundation','fluency_practice','numeric','A drink is made with 1 cup of syrup for every 4 cups of water. How many cups of water are needed for 3 cups of syrup?',2,'12 cups','The ratio is 1:4. Multiply both parts by 3: 3 cups syrup need 12 cups water.'),
('Seeing ratios in pictures and recipes','grade_level','fluency_practice','short_answer','A class has 12 girls and 18 boys. Write the ratio of girls to boys in simplest form.',2,'2:3','12:18 simplifies by dividing both parts by 6, giving 2:3.'),
('Seeing ratios in pictures and recipes','grade_level','application','numeric','A recipe uses 3 cups of flour for 4 cups of milk. How much milk is needed for 9 cups of flour?',2,'12 cups','The scale factor from 3 to 9 is 3. Multiply 4 cups by 3 to get 12 cups.'),
('Seeing ratios in pictures and recipes','advanced','application','short_answer','Mixture A has 6 red beads for every 15 blue beads. Mixture B has 2 red beads for every 5 blue beads. Are the mixtures in the same ratio? Explain.',3,'Yes','6:15 simplifies by dividing both parts by 3 to 2:5, which matches Mixture B.'),
('Seeing ratios in pictures and recipes','advanced','reasoning_challenge','extended_response','A learner says 1:3 and 3:1 describe the same mixture because they use the same numbers. Explain why this is incorrect and give an example.',3,'The order changes the comparison','1:3 means 1 first quantity for every 3 second quantity. 3:1 reverses that relationship. For example, 1 red to 3 blue is not the same as 3 red to 1 blue.'),
('How much for one? Rates and percentages','foundation','concept_recall','numeric','A pack contains 10 apples in 2 bags. How many apples are there per bag?',1,'5 apples per bag','Divide 10 apples by 2 bags: 5 apples per bag.'),
('How much for one? Rates and percentages','foundation','fluency_practice','numeric','Find 25% of 40.',1,'10','25% is one quarter. 40 divided by 4 is 10.'),
('How much for one? Rates and percentages','grade_level','fluency_practice','numeric','A car travels 180 kilometres in 3 hours at a constant speed. Find its unit rate in kilometres per hour.',2,'60 km/h','180 divided by 3 equals 60 kilometres per hour.'),
('How much for one? Rates and percentages','grade_level','application','short_answer','Four notebooks cost $12. Six notebooks cost $15. Which offer has the lower unit price, and what is that price?',2,'Six notebooks at $2.50 each','First offer: 12÷4=$3 each. Second offer: 15÷6=$2.50 each. The second offer is cheaper per notebook.'),
('How much for one? Rates and percentages','advanced','application','numeric','A jacket costs $50. It is discounted by 20%, then 10% sales tax is added to the discounted price. Find the final price.',3,'$44','20% of $50 is $10, so the discounted price is $40. Ten percent of $40 is $4. Final price = $44.'),
('How much for one? Rates and percentages','advanced','reasoning_challenge','extended_response','Why is a 20% discount followed by a 20% increase not the same as returning to the original price? Demonstrate using an original price of $100.',3,'$96, not $100','20% off $100 gives $80. A 20% increase on $80 is $16, giving $96. The second percentage is calculated on a smaller base.'),
('What does it mean to divide by a fraction?','foundation','concept_recall','numeric','How many one-fourth pieces fit into three-fourths?',1,'3','Three quarters contain three pieces of size one quarter, so 3/4 ÷ 1/4 = 3.'),
('What does it mean to divide by a fraction?','foundation','fluency_practice','numeric','Calculate 2/3 ÷ 1/3.',1,'2','Divide by multiplying by the reciprocal: 2/3 × 3/1 = 2.'),
('What does it mean to divide by a fraction?','grade_level','fluency_practice','numeric','Calculate 5/6 ÷ 1/3 and show the reciprocal method.',2,'5/2 or 2 1/2','5/6 × 3/1 = 15/6 = 5/2 = 2 1/2.'),
('What does it mean to divide by a fraction?','grade_level','application','numeric','You have 3/4 litre of juice. Each cup holds 1/8 litre. How many full cups can you fill?',2,'6 cups','Compute 3/4 ÷ 1/8 = 3/4 × 8 = 6.'),
('What does it mean to divide by a fraction?','advanced','application','numeric','A ribbon is 6/5 metres long. It is cut into pieces that are each 3/10 metre long. How many pieces can be made?',3,'4 pieces','6/5 ÷ 3/10 = 6/5 × 10/3 = 60/15 = 4.'),
('What does it mean to divide by a fraction?','advanced','reasoning_challenge','extended_response','Compare 1/2 ÷ 1/4 with 1/4 ÷ 1/2. Calculate both and explain why the answers differ.',3,'2 and 1/2','1/2 ÷ 1/4 = 2, while 1/4 ÷ 1/2 = 1/2. Division is not commutative: swapping dividend and divisor changes the quotient.'),
('Precision with long division and decimals','foundation','concept_recall','numeric','Calculate 4.2 + 1.3.',1,'5.5','Align decimal points and add: 4.2 + 1.3 = 5.5.'),
('Precision with long division and decimals','foundation','fluency_practice','numeric','Calculate 3.6 × 0.5.',1,'1.8','Half of 3.6 is 1.8.'),
('Precision with long division and decimals','grade_level','fluency_practice','numeric','Calculate 7.56 ÷ 3.',2,'2.52','756 hundredths divided by 3 is 252 hundredths, which is 2.52.'),
('Precision with long division and decimals','grade_level','application','numeric','Apples cost $4.20 per kilogram. Find the cost of 3.5 kilograms.',2,'$14.70','4.20 × 3.5 = 4.20 × (3 + 0.5) = 12.60 + 2.10 = $14.70.'),
('Precision with long division and decimals','advanced','application','numeric','A school has 864 worksheets to divide equally among 24 classes. How many worksheets does each class receive?',3,'36 worksheets','864 ÷ 24 = 36 because 24 × 36 = 864.'),
('Precision with long division and decimals','advanced','reasoning_challenge','extended_response','Estimate 19.8 × 0.49 before calculating. Then calculate exactly and explain why the estimate is sensible.',3,'9.702; estimate about 10','19.8 is close to 20 and 0.49 is close to 0.5, so the estimate is 20 × 0.5 = 10. Exact product: 19.8 × 0.49 = 9.702, which is close to 10.'),
('Number detectives: structure, negatives and coordinates','foundation','concept_recall','numeric','Find the greatest common factor of 12 and 18.',1,'6','The common factors are 1, 2, 3 and 6. The greatest common factor is 6.'),
('Number detectives: structure, negatives and coordinates','foundation','fluency_practice','numeric','Find the least common multiple of 4 and 6.',1,'12','The first common multiple of 4 and 6 is 12.'),
('Number detectives: structure, negatives and coordinates','grade_level','fluency_practice','short_answer','Arrange these integers in ascending order: -3, 2, -1, 0.',2,'-3, -1, 0, 2','On a number line, values farther left are smaller. The order is -3, -1, 0, 2.'),
('Number detectives: structure, negatives and coordinates','grade_level','application','numeric','One bus route arrives every 6 minutes and another every 8 minutes. If they arrive together now, after how many minutes will they next arrive together?',2,'24 minutes','Find LCM(6,8). The first common multiple is 24, so they next meet after 24 minutes.'),
('Number detectives: structure, negatives and coordinates','advanced','application','short_answer','A point starts at (-2, 3). It moves 5 units right and 4 units down. Write its new coordinates.',3,'(3, -1)','Add 5 to x: -2+5=3. Subtract 4 from y: 3-4=-1. New point is (3,-1).'),
('Number detectives: structure, negatives and coordinates','advanced','reasoning_challenge','extended_response','Two numbers have the same absolute value but are not equal. Give an example and explain what absolute value represents.',3,'Example: -5 and 5','The numbers -5 and 5 both have absolute value 5. Absolute value is distance from zero on the number line, not direction.'),
('From words to algebraic expressions','foundation','concept_recall','short_answer','Write an algebraic expression for ''5 more than a number n''.',1,'n + 5','More than means addition, so add 5 to n.'),
('From words to algebraic expressions','foundation','fluency_practice','numeric','Evaluate 3x when x = 4.',1,'12','Substitute 4 for x: 3 × 4 = 12.'),
('From words to algebraic expressions','grade_level','fluency_practice','numeric','Evaluate 2a + 3 when a = 5.',2,'13','Substitute 5: 2(5)+3=10+3=13.'),
('From words to algebraic expressions','grade_level','application','short_answer','A bag contains x marbles. A second bag contains 7 more marbles than the first. Write an expression for the total number of marbles.',2,'2x + 7','The first bag has x. The second has x+7. Total = x+(x+7)=2x+7.'),
('From words to algebraic expressions','advanced','application','extended_response','A club charges a $7 joining fee and $3 for each visit. Write an expression for v visits and calculate the total for 5 visits.',3,'7 + 3v; $22','The expression is 7+3v. For v=5, 7+3(5)=7+15=$22.'),
('From words to algebraic expressions','advanced','reasoning_challenge','extended_response','Show that 3(x + 4) + 2x is equivalent to 5x + 12. Name the property used.',3,'5x + 12; distributive property','Distribute 3: 3x+12+2x. Combine like terms 3x+2x=5x, giving 5x+12.'),
('Balance, solve and represent constraints','foundation','concept_recall','numeric','Solve x + 6 = 14.',1,'8','Subtract 6 from both sides: x=8.'),
('Balance, solve and represent constraints','foundation','fluency_practice','short_answer','Write an expression for twice a number y, then add 3.',1,'2y + 3','Twice y is 2y. Adding 3 gives 2y+3.'),
('Balance, solve and represent constraints','grade_level','fluency_practice','numeric','Solve 3x = 21.',2,'7','Divide both sides by 3: x=7.'),
('Balance, solve and represent constraints','grade_level','application','short_answer','A learner needs at least 12 points to earn a badge. Write an inequality for the number of points p.',2,'p ≥ 12','At least 12 includes 12 and all larger values, so p≥12.'),
('Balance, solve and represent constraints','advanced','application','numeric','Solve 3x + 4 = 19 and check your answer by substitution.',3,'5','Subtract 4: 3x=15. Divide by 3: x=5. Check: 3(5)+4=19.'),
('Balance, solve and represent constraints','advanced','reasoning_challenge','extended_response','A learner solves 2(x + 3) = 14 and says x = 4. Verify the solution and explain the steps.',3,'x = 4','Divide both sides by 2: x+3=7. Subtract 3: x=4. Check: 2(4+3)=14.'),
('How one quantity changes with another','foundation','concept_recall','short_answer','The rule is y = 2x. Complete the values of y when x is 1, 2 and 3.',1,'2, 4, 6','Substitute each x value: y=2(1)=2, y=2(2)=4, y=2(3)=6.'),
('How one quantity changes with another','foundation','fluency_practice','short_answer','A taxi fare depends on the number of kilometres travelled. Which quantity is dependent: the fare or the number of kilometres?',1,'The fare','The fare changes according to the distance travelled, so fare is dependent and distance is independent.'),
('How one quantity changes with another','grade_level','fluency_practice','numeric','A cyclist travels at 60 km per hour. Use d = 60t to find the distance travelled in 2.5 hours.',2,'150 km','d=60×2.5=150 kilometres.'),
('How one quantity changes with another','grade_level','application','short_answer','A ticket costs $5 and there is a fixed $3 booking fee. Write an equation for total cost C for t tickets.',2,'C = 5t + 3','Multiply $5 by t tickets, then add the $3 fixed fee.'),
('How one quantity changes with another','advanced','application','extended_response','A water tank contains 120 litres and drains at 5 litres per minute. Write a rule for the amount W after m minutes and find W after 8 minutes.',3,'W = 120 - 5m; 80 litres','Subtract 5m from the starting 120 litres. For 8 minutes, W=120-5(8)=80 litres.'),
('How one quantity changes with another','advanced','reasoning_challenge','numeric','Two plans have costs A=3x and B=2x+4. Find the value of x at which the plans cost the same.',3,'4','Set 3x=2x+4. Subtract 2x from both sides: x=4. Both plans then cost $12.'),
('Breaking complex shapes into simpler pieces','foundation','concept_recall','numeric','Find the area of a triangle with base 6 cm and perpendicular height 4 cm.',1,'12 cm²','Area = 1/2 × base × height = 1/2 × 6 × 4 = 12 cm².'),
('Breaking complex shapes into simpler pieces','foundation','fluency_practice','numeric','Find the area of a rectangle with length 8 cm and width 3 cm.',1,'24 cm²','Area = length × width = 8×3=24 cm².'),
('Breaking complex shapes into simpler pieces','grade_level','fluency_practice','numeric','A parallelogram has base 9 cm and perpendicular height 4 cm. Find its area.',2,'36 cm²','Area of a parallelogram = base × perpendicular height = 9×4=36 cm².'),
('Breaking complex shapes into simpler pieces','grade_level','application','numeric','A shape is made from a 6 cm by 4 cm rectangle and a triangle with base 4 cm and height 3 cm attached without overlap. Find the total area.',2,'30 cm²','Rectangle area=24 cm². Triangle area=1/2×4×3=6 cm². Total=30 cm².'),
('Breaking complex shapes into simpler pieces','advanced','application','numeric','A rectangular garden is 10 m long and 6 m wide. A 3 m by 2 m rectangular pond is inside it. Find the garden area not covered by the pond.',3,'54 m²','Garden area=10×6=60 m². Pond area=3×2=6 m². Remaining area=60-6=54 m².'),
('Breaking complex shapes into simpler pieces','advanced','reasoning_challenge','extended_response','Two triangles have the same base of 8 cm and heights of 5 cm and 7 cm. Which has the greater area and by how much?',3,'The 7 cm height triangle; 8 cm² greater','Areas are 1/2×8×5=20 cm² and 1/2×8×7=28 cm². Difference=8 cm².'),
('Packing space and mapping 3D forms','foundation','concept_recall','numeric','Find the volume of a rectangular prism that is 3 units long, 2 units wide and 4 units high.',1,'24 cubic units','Volume=length×width×height=3×2×4=24 cubic units.'),
('Packing space and mapping 3D forms','foundation','fluency_practice','short_answer','The point (2, -3) is in which quadrant of the coordinate plane?',1,'Quadrant IV','The x-coordinate is positive and y-coordinate is negative, so the point is in Quadrant IV.'),
('Packing space and mapping 3D forms','grade_level','fluency_practice','numeric','Find the surface area of a rectangular prism with dimensions 3 cm, 2 cm and 1 cm.',2,'22 cm²','Surface area=2(lw+lh+wh)=2(6+3+2)=22 cm².'),
('Packing space and mapping 3D forms','grade_level','application','numeric','A box measures 2.5 cm by 4 cm by 3 cm. Find its volume.',2,'30 cm³','Volume=2.5×4×3=10×3=30 cm³.'),
('Packing space and mapping 3D forms','advanced','application','numeric','A prism has dimensions 1.5 units, 2 units and 4 units. Find its volume and include the correct unit.',3,'12 cubic units','Volume=1.5×2×4=3×4=12 cubic units.'),
('Packing space and mapping 3D forms','advanced','reasoning_challenge','extended_response','Find the horizontal distance between the points (-2, 3) and (4, 3). Explain why subtracting the x-coordinates works.',3,'6 units','The y-coordinates are equal, so the segment is horizontal. Distance=4-(-2)=6 units.'),
('What makes a question statistical?','foundation','concept_recall','short_answer','Which is a statistical question: ''How many minutes does each Grade 6 student read daily?'' or ''How many days are in a week?'' Explain briefly.',1,'The first question','Reading time varies from student to student. The number of days in a week is fixed.'),
('What makes a question statistical?','foundation','fluency_practice','numeric','Find the median of 2, 4, 4, 6, 8.',1,'4','The data are already ordered. The middle value is 4.'),
('What makes a question statistical?','grade_level','application','numeric','Find the mean of 4, 6, 8 and 10.',2,'7','Add the values: 4+6+8+10=28. Divide by 4 to get 7.'),
('What makes a question statistical?','grade_level','reasoning_challenge','extended_response','For the data 2, 3, 3, 4, 18, find the mean and median. Which better represents a typical value?',3,'Mean 6; median 3; median is more representative','The mean is 30÷5=6. The median is 3. The unusually high value 18 pulls the mean upward, so the median better represents a typical value.'),
('What makes a question statistical?','advanced','application','extended_response','A school is comparing typical travel times for students, and a few students travel much longer than most. Which measure of centre is likely to be more representative: mean or median? Explain.',3,'Median','The median is less affected by unusually large travel times, so it can better represent a typical student''s travel time when the distribution has extreme values.'),
('What makes a question statistical?','advanced','reasoning_challenge','numeric','A data set has values 3, 5, 7 and 10. Find its range and explain what the range tells you.',3,'7','Range=maximum−minimum=10−3=7. It describes the spread from the smallest to the largest value.'),
('Tell the story of data with plots','foundation','concept_recall','numeric','The values are 1, 1, 2, 3, 3, 3. Which value appears most often?',1,'3','The value 3 appears three times, more than any other value.'),
('Tell the story of data with plots','foundation','fluency_practice','numeric','Find the range of 4, 6, 9 and 10.',1,'6','Range=10−4=6.'),
('Tell the story of data with plots','grade_level','fluency_practice','numeric','Find the median of 2, 4, 5, 7, 8 and 10.',2,'6','There are six values, so average the two middle values: (5+7)÷2=6.'),
('Tell the story of data with plots','grade_level','application','numeric','A histogram has 5 observations in the 0–9 interval and 7 observations in the 10–19 interval. How many observations are shown altogether?',2,'12','Add the frequencies: 5+7=12 observations.'),
('Tell the story of data with plots','advanced','application','extended_response','You are displaying the heights of 40 students. Would a histogram or a line graph usually be more appropriate? Explain.',3,'Histogram','Heights are numerical measurements grouped into intervals. A histogram shows the distribution and frequency of values across intervals.'),
('Tell the story of data with plots','advanced','reasoning_challenge','numeric','Find the interquartile range of 2, 4, 5, 7, 8, 10, 12 using the lower and upper halves around the median.',3,'6','The median is 7. Lower half 2,4,5 has Q1=4. Upper half 8,10,12 has Q3=10. IQR=10−4=6.')
),
targets as (
 select h.id as homework_set_id,i.*,
        row_number() over (
          partition by h.id
          order by case i.difficulty_band when 'foundation' then 1 when 'grade_level' then 2 else 3 end,
                   case i.task_type when 'concept_recall' then 1 when 'fluency_practice' then 2 when 'application' then 3 else 4 end
        ) as sequence_no
 from input i
 join public.curriculum_lessons l on l.title=i.lesson_title
 join public.curriculum_homework_sets h on h.lesson_id=l.id
 join public.curriculum_topics t on t.id=l.topic_id
 join public.curriculum_units u on u.id=t.unit_id
 join public.curricula c on c.id=u.curriculum_id
 where c.code='US-CCSS-MATH-G6-STARTER-2027'
),
inserted as (
 insert into public.curriculum_homework_items(homework_set_id,sequence_no,difficulty_band,task_type,response_type,prompt,marks)
 select homework_set_id,sequence_no,difficulty_band,task_type,response_type,jsonb_build_object('text',prompt_text),marks
 from targets
 on conflict(homework_set_id,sequence_no) do update set
  difficulty_band=excluded.difficulty_band,task_type=excluded.task_type,response_type=excluded.response_type,
  prompt=excluded.prompt,marks=excluded.marks
 returning id,homework_set_id,sequence_no
)
insert into public.curriculum_homework_solutions(item_id,correct_answer,worked_solution,marking_criteria)
select ins.id,jsonb_build_object('value',t.answer_text),t.worked_solution,
       jsonb_build_object('marks',t.marks,'expectation','Award credit for correct reasoning and clearly presented working.')
from inserted ins
join targets t on t.homework_set_id=ins.homework_set_id and t.sequence_no=ins.sequence_no
on conflict(item_id) do update set
 correct_answer=excluded.correct_answer,worked_solution=excluded.worked_solution,
 marking_criteria=excluded.marking_criteria,updated_at=now();