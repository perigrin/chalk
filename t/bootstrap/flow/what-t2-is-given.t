# ABOUTME: Loader->load gives T2 a graph whose types are the flow analysis's, with each conversion its operators need,
# ABOUTME: and without what only the analysis needed: no Pi node is left, and no node reads one.
use 5.42.0;
use utf8;
use Test::More;
use lib 't/lib';
use Chalk::Test::FlowCase qw(wire_of);
use Chalk::IR::Loader;

sub loaded ( $program, %with ) { return Chalk::IR::Loader->load( wire_of($program), %with ) }

# printed($graphs, $sub) -> the operands of its prints, but for the newline and the handle.
sub printed ( $graphs, $sub = '__PROGRAM__' ) {
    return map { $_->inputs->[0] } grep { $_->operation eq 'Print' } $graphs->{"main::$sub"}->nodes->@*;
}

subtest 'a type is the analysis\'s' => sub {
    my ($p) = printed( loaded('my $x = @ARGV ? 1 : "a"; my @a = ($x); push @a, 2; my ($y) = @a; print "$y";') );
    ok $p, 'found the print' or return;
    my ($sum) = printed( loaded('my @a = (1, 2); push @a, 3; my $n = 0; $n += $_ for @a; print $n;') );
    is $sum->operation, 'Coerce', 'what is printed is made text';
    is $sum->from_repr, 'Num', '...from the number it is';
    is $sum->inputs->[0]->stamp_name, 'Num', '...of the type found';
};

subtest 'text that is written as a number is text here' => sub {
    my ($text) = printed( loaded('my $s = "12"; print $s;') );
    isnt $text->operation, 'Coerce', '"12" is no number to convert';
    is $text->stamp_name, 'Str', '...for it and 12 are not the same under & and |';
    my ($number) = printed( loaded('my $s = 12; print $s;') );
    is $number->operation, 'Coerce', 'a number is converted';
    is $number->from_repr, 'Int', '...from a whole number';
    is $number->stamp_name, 'Str', '...to text';
    my ($masked) = printed( loaded('my $s = "12"; my $n = ($s . "0") & 255; print $n;') );
    is $masked->from_repr, 'Int', 'text & a number is a number';
    ($masked) = printed( loaded('no feature "bitwise"; my $s = "12"; my $n = ($s . "0") & 255; print $n;') );
    is $masked->from_repr, 'Int', '...also where perl looks at the operands';
    my ($both) = printed( loaded('no feature "bitwise"; my $s = "12"; my $n = ($s . "0") & ($s . "1"); print $n;') );
    is $both->stamp_name, 'Str', 'text & text may be text';
};

subtest 'text that is text is not converted' => sub {
    my ($p) = printed( loaded('my $s = "a"; $s .= "b" if @ARGV; print $s;') );
    isnt $p->operation, 'Coerce', 'there is nothing to do';
    is $p->stamp_name, 'Str', '...for a text';
};

subtest 'a sub that others may call takes anything' => sub {
    my $program = 'sub f { my $x = shift; $x = 1 if !@_; print $x; return } f(1);';
    my ($known) = printed( loaded($program), 'f' );
    is $known->from_repr, 'Int', 'all of its calls are here: a whole number';
    my ($any) = printed( loaded( $program, whole => false ), 'f' );
    is $any->from_repr, 'Scalar', 'others may call it: any value';
};

subtest 'nothing of a test\'s proof is left in the graph' => sub {
    my $graphs = loaded('sub f { my $x = shift; if (defined $x) { return $x + 1 } return ref $x ? 2 : 3 } print f(1), f(undef);');
    my @all  = map { $_->nodes->@* } values %$graphs;
    is scalar( grep { $_->operation eq 'Pi' } @all ), 0, 'no Pi node';
    is scalar( grep { my $n = $_; grep { blessed($_) && $_->operation eq 'Pi' } ( $n->inputs // [] )->@*, ( $n->consumers // [] )->@* } @all ), 0, '...and none is read or reads';
};

subtest 'None is only for a call that never comes back' => sub {
    my $graphs = loaded(<<~'EOP');
        use v5.42;
        sub unused ($n) { my %h = (a => $n); return { of => \%h, sum => $n + 1 } }
        sub gone { die "no\n" }
        print "x" if @ARGV; my $v = gone(); print $v;
        EOP
    my @unused = grep { $_ isa Chalk::IR::Value } $graphs->{'main::unused'}->nodes->@*;
    is join( ' ', map { $_->operation } grep { $_->stamp_name eq 'None' } @unused ), '', 'what no value came to is not None: nothing calls the sub';
    is join( ' ', map { $_->stamp_name } grep { $_->operation eq 'Ref' } @unused ), 'HashRef', '...it is what T1 said, where T1 knew';
    is join( ' ', map { $_->stamp_name } grep { $_->operation eq 'Parameter' } @unused ), 'Scalar', '...and any value where it did not';
    my ($call) = grep { $_->operation eq 'Call' && ( $_->name // '' ) =~ /gone\z/ } $graphs->{'main::__PROGRAM__'}->nodes->@*;
    is $call->stamp_name, 'None', 'a call that always dies has none';
};

subtest 'a reference to a hash is a HashRef, whichever hash it is' => sub {
    my $graphs = loaded( <<~'EOP', whole => false );
        use v5.42; use feature 'class'; no warnings 'experimental::class';
        class P { field %u; field @l; method hash () { return \%u } method list () { return \@l } }
        sub write ($r) { $$r = 1; return }
        sub both ($r) { return [ \$r->%*, \$r->@* ] }
        EOP
    for ( [ hash => 'HashRef' ], [ list => 'ArrayRef' ] ) {
        my ( $sub, $type ) = $_->@*;
        is join( ' ', map { $_->stamp_name } grep { $_->operation eq 'Ref' } $graphs->{"P::$sub"}->nodes->@* ), $type, "a field's: $sub";
    }
    is join( ' ', sort map { $_->stamp_name } grep { $_->operation eq 'Ref' } $graphs->{'main::both'}->nodes->@* ), 'ArrayRef HashRef', 'one that a parameter leads to';
};

subtest 'the type of an object names its class' => sub {
    my $graphs = loaded(<<~'EOP');
        use v5.42; use feature 'class'; no warnings 'experimental::class';
        class Top { method me () { return $self } }
        class Under :isa(Top) { }
        class Other { }
        sub one ()    { return Top->new }
        sub below ()  { return Under->new }
        sub either () { return @ARGV ? Under->new : Other->new }
        sub maybe ()  { return @ARGV ? Other->new : undef }
        sub named ()  { my $class = @ARGV ? "Top" : "Other"; return $class->new }
        sub plain ()  { return bless {}, "P" }
        print ref($_), "\n" for one(), below(), either(), maybe(), named(), plain(), Top->new->me, Under->new->me;
        EOP
    for ( [ one => 'Object[Top]' ], [ below => 'Object[Under]' ], [ either => 'Object[Other]|Object[Under]' ], [ maybe => 'Maybe[Object[Other]]' ],
        [ named => 'Object[Other]|Object[Top]' ], [ plain => 'BlessedRef' ] )
    {
        my ( $sub, $type ) = $_->@*;
        my ($call) = grep { $_->operation eq 'Return' } $graphs->{"main::$sub"}->nodes->@*;
        is $call->inputs->[0]->stamp->name, $type, $sub;
    }
    my ($self) = grep { $_->operation eq 'Return' } $graphs->{'Top::me'}->nodes->@*;
    is $self->inputs->[0]->stamp->name, 'Object[Top]', 'what is of a class and of one under it is of the first';
};

subtest 'no value is Unknown' => sub {
    my $graphs = loaded(<<~'EOP');
        use feature 'class'; no warnings 'experimental::class';
        class K { field @x; field %h; method go ($v) { @x = (); %h = (); push @x, $v; return scalar @x } }
        print K->new->go(3);
        EOP
    my @cleared = grep { $_->operation eq 'Assign' } $graphs->{'K::go'}->nodes->@*;
    is scalar(@cleared), 2, 'found what empties the fields';
    is $_->stamp->name, 'List', '...which is a list' for @cleared;
    my @unknown = grep { $_ isa Chalk::IR::Value && !( $_->operation eq 'Phi' && $_->memory ) && $_->stamp && $_->stamp->is('Unknown') }
        map { $_->nodes->@* } values $graphs->%*;
    is scalar(@unknown), 0, 'nor is any other value (a merge of memory is none)';
};

subtest 'what nothing calls gives a list only where it may give several' => sub {
    my $graphs = loaded(<<~'EOP');
        use v5.42; no warnings;
        sub one ($r) { for my $t (qw(A B)) { return $t if $r->isa($t) } return '' }
        sub two ($x) { my $t = one($x); $t = lc $x if $t; $x =~ s/a/b/ if $x; return $x }
        sub some ($r) { return $r ? @$r : () }
        sub never ($x) { my @a = some($x); return two($x) . one($x) . "@a" }
        print 1;
        EOP
    my $of = sub ($name) { return [ map { $_->stamp->name } grep { $_->operation =~ /\A(?:Assign|Phi|TernaryExpr)\z/ && $_->stamp && !( $_->operation eq 'Phi' && $_->memory ) } $graphs->{"main::$name"}->nodes->@* ] };
    my $two = $of->('two');
    cmp_ok scalar(@$two), '>=', 2, 'found a store into $x and a choice of a value';
    is scalar( grep { $_ eq 'List' } @$two ), 0, '...each is one value';
    ok scalar( grep { $_ eq 'List' } $of->('some')->@* ), 'an array or nothing is a list';
};

subtest 'a field of a class with a parent is its own' => sub {
    my $graphs = loaded(<<~'EOP');
        use v5.42; use feature 'class'; no warnings 'experimental::class';
        class P { field $p = 1; field $q = 2; method sum () { return $p + $q } }
        class C :isa(P) { field $one = 5; field $two = 6; field @many = (7, 8); field %by = (k => 3); field $last = 9;
            method set ($v) { $one = $v; return $one } }
        print C->new->set('x'), C->new->sum;
        EOP
    my ($store) = grep { $_->operation eq 'Assign' } $graphs->{'C::set'}->nodes->@*;
    is $store->stamp->name, 'Str', 'what is stored in one that perl numbers as the parent numbers none';
};

done_testing;
