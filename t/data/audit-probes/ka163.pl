my @r = ({ inputs => [7] }, {}, { inputs => [] }); my @q = map { ( $_->{inputs} // [] )->[0] // () } @r; print scalar(@q), " @q\n";
