sub two { 2 } *alias = \&two; print alias(), "\n"; *x = \5; our $x; print "$x\n"; *arr = [1,2]; our @arr; print "@arr\n";
