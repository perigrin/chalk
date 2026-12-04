package G; sub new { my ($c, $cb) = @_; bless { cb => $cb }, $c } sub DESTROY { $_[0]{cb}->() } package main; my $t = ""; { my $g = G->new(sub { $t .= "released" }); $t .= "held;" } print "$t\n";
