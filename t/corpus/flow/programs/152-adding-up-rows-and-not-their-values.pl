# adding up rows and not their values
use v5.44;
my $total = 0;
for my $row ([1, 2], [3, 4]) {
    #! $row  Num
    $total += $row;
}
