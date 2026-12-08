package A { sub new { my ($c, %a) = @_; bless {%a}, $c } sub v { $_[0]{v} } } my $cls = 'A'; my $x = $cls->new(v => 4); print ref($x), " ", $x->v, "\n";
