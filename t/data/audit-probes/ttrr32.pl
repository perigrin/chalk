my $n = 0; for my $i (1 .. 100) { my $s = $i % 15 == 0 ? "FizzBuzz" : $i % 5 == 0 ? "Buzz" : $i % 3 == 0 ? "Fizz" : $i; $n += length $s } print "$n\n";
