package V; use overload 'bool' => sub { 0 }; sub new { bless {}, shift } package main; my @l = grep { $_ } V->new, 1, V->new; print scalar(@l), "\n";
