sub f { $_[0] = 9 } my %h; f($h{k}); print exists $h{k} ? "e $h{k}" : 'n', "\n";
