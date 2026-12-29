# a reference taken for a count is an error perl does not report
use v5.44;
sub user_count ($users) { return $users }
my $count = user_count({ ann => 1 });
#! $count  Num
my $many = $count > 10;
#~ $many  True | False
