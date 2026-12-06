sub mk { sub { $_[0] + 1 } } my @l = (mk(), mk()); print scalar(grep { $_ == $l[0] } @l), "\n";
