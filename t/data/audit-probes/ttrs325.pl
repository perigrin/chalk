sub mk { return sub { "k" } } my %h; $h{mk()}++; $h{mk()}++; print scalar(keys %h), "\n";
