use strict; sub r { [1] } my $v = eval { my %c = %{r()}; 1 }; print defined $v ? "v" : "died", "\n";
