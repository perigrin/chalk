package V; use overload '""' => sub { "S" }; sub new { bless {}, shift } package main; eval { die V->new }; print "$@", ref($@), "\n";
