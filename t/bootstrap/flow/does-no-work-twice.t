# ABOUTME: Chalk::IR::Analysis::Flow does not do again what it has done: a search looks only at what may write its
# ABOUTME: variable, what is handed on is only what is new, and a fact of the whole program wakes only who asked for it.
use 5.42.0;
use lib 'lib', 't/lib';
use Test::Chalk;
use Chalk::Test::FlowCase qw(wire_of graphs);
use Chalk::IR::Analysis::Flow;

my $SON = $ENV{PERL5_SON_LIB} // "$ENV{HOME}/dev/perl5-son/lib";
plan skip_all => "perl5-son not found at $SON (set PERL5_SON_LIB)" unless -f "$SON/B/SoN.pm";

# (how often each of these runs: the work itself, whatever the machine)
my %ran;
for my $name (qw(_effect _put _look _laid _work)) {
    no strict 'refs';
    no warnings 'redefine';
    my $method = \&{"Chalk::IR::Analysis::Flow::$name"};
    *{"Chalk::IR::Analysis::Flow::$name"} = sub ( $self, @of ) { $ran{$name}++; return $self->$method(@of) };
}
# (the item that came last first: an order that shows each thing that is done again)
my $last_first = sub ($n) { return $n - 1 };
my sub count ( $name, $source, %with ) {
    %ran = ();
    my $graphs = graphs( wire_of("use v5.42; no warnings;\n$source\n") );
    Chalk::IR::Analysis::Flow->run( $graphs, %with );
    return $ran{$name} // 0;
}
# grows(COUNTED, NAME, SOURCE of a size): four times the program takes at most five times the work.
my sub grows ( $counted, $name, $source, %with ) {
    my ( $small, $big ) = map { count( $counted, $source->($_), %with ) } 10, 40;
    ok( $small && $big <= 5 * $small, $name ) || diag("$counted ran $small times, and $big for a program four times as long");
}

grows( '_effect', 'a read does not look at the writes of other variables', sub ($n) {
    return "our \$x = 1; our \$y = 0;\n" . join '', map {"\$y = $_; say \$x;\n"} 1 .. $n;
} );
my $ways = sub ($n) {
    return "our \$x = 1; our \$y = 0;\n" . join '', map {"if (\@ARGV > $_) { \$y = $_ } say \$x;\n"} 1 .. $n;
};
is( count( '_work', $ways->(40) ), count( '_work', $ways->(10) ), '... nor asks where ways meet, if none of them writes it' );
grows( '_put', 'a copy of an array gets what the array has got since', sub ($n) {
    return "our \@a; our \@b;\nsub copied { \@b = \@a; return }\n"
        . join( '', map {"sub w$_ { \$a[$_] = copied(); \$b[$_] }\n"} 1 .. $n )
        . join '', map {"w$_();\n"} 1 .. $n;
}, pick => $last_first );
grows( '_laid', 'the list of a call is made once for all the subs that it may run', sub ($n) {
    return join( '', map {"package K$_ { sub new { my (\$c, \@a) = \@_; bless [\@a] } }\n"} 1 .. $n ) . "my \$k = Unseen::name(); my \$o = \$k->new(1, 2);\n";
}, pick => $last_first );
{
    my $woken = sub ($n) {
        my $rest = join '', map {"say '$_' . 'b';\n"} 1 .. $n;
        return count( '_look', "my \$r = Unseen::ref(); \$\$r = 1; \$\$r = 'a'; \$\$r = [];\n$rest" ) - count( '_look', $rest );
    };
    is( $woken->(40), $woken->(10), 'what is written anywhere does not wake what has nothing to do with it' );
}

done_testing;
