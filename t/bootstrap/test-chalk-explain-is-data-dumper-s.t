# ABOUTME: Test::Chalk's explain renders what Data::Dumper (Indent 1, Terse, Sortkeys) renders,
# ABOUTME: byte for byte, without loading it: a module chalk does not compile in.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Data::Dumper ();
$Data::Dumper::Useperl = 1;   # (its pure-perl code: XS quotes a number by how perl last stored it)

# WHY. explain did `require Data::Dumper` at run time, which T2 refuses (a
# module not compiled in), and 71 test files call it. Its output is only
# ever a diagnostic, but a changed one would differ from what perl prints.
my $obj = bless { k => [ 1, 'two' ] }, 'Some::Class';
my @cases = (
    [ { b => 2, a => 1 } ],
    [ [ 1, 'x', undef, -3, 3.5, '007', '', "it's", "a\\b" ] ],
    [ { list => [ 1, [ 2, 3 ], {} ], h => { z => undef }, e => [] } ],
    [ $obj ],
    [ bless [ 'q' ], 'Arr' ],
    [ \'scalar' ],
    [ \\1 ],
    [ 'plain', 42 ],
    [ { 10 => 'a', 9 => 'b', 'x y' => 1, '-k' => 2, k1 => 3 } ],
    [ 1234567890 ],
    [ [ 1234567890, 123456789, -0, '+1', '1e3', ' 1' ] ],
    do { my $x = [1]; [ { a => { b => $x }, c => $x } ] },
    do { my $c = []; push $c->@*, $c; [$c] },
    do { my $s = \"z"; [ [ $s, $s ] ] },
    [ { a => \"s", b => [ sub {1} ] } ],
    [ bless( { a => [] }, "it's" ) ],
    [ [ "x\ny", -0.0, 1.0 ] ],
);
for my $c (@cases) {
    my @want = map { ref $_ ? Data::Dumper->new( [$_] )->Indent(1)->Terse(1)->Sortkeys(1)->Dump : $_ } @$c;
    is_deeply( [ explain(@$c) ], \@want, 'explain: ' . join( ' ', map { ref $_ || $_ } @$c ) );
}
{
    open my $fh, "<", "t/lib/Test/Chalk.pm" or die $!;
    my $src = do { local $/; <$fh> };
    unlike( $src, qr/(?:use|require)\s+Data::Dumper/, "Test::Chalk loads no Data::Dumper" );
}
done_testing;
