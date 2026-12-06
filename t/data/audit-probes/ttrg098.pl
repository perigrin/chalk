sub f1 { 1 } my @l = (\&f1) x 3; print scalar(grep { $_ == \&f1 } @l), "\n";
