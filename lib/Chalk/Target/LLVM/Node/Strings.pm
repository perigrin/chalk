# ABOUTME: Chalk::Target::LLVM::Node's op classes, one per LLVM op, each printing its own
# ABOUTME: line of .ll (to_ll): string operations through the runtime: concat, compare, case, length, substr, index, join.
use 5.42.0;
use utf8;
use experimental 'class';
no warnings 'experimental::class';

class Chalk::Target::LLVM::Node::Concat :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Str @t2_concat') } }
class Chalk::Target::LLVM::Node::StrCmp :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('i64 @t2_strcmp') } }
# (S: of %Slots, whose strings may be tagged utf8; the answer too)
class Chalk::Target::LLVM::Node::ConcatS :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_concat_s') } }
class Chalk::Target::LLVM::Node::StrCmpS :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('i64 @t2_strcmp_s') } }
class Chalk::Target::LLVM::Node::JoinS :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_join_s') } }
class Chalk::Target::LLVM::Node::SlotUstr :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Str @t2_slot_ustr_own') } }
class Chalk::Target::LLVM::Node::Stringify :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_stringify') } }
class Chalk::Target::LLVM::Node::TagLost :isa(Chalk::Target::LLVM::Node) { method to_ll () { 'store i1 true, i1* @t2_tag_lost' } }
class Chalk::Target::LLVM::Node::AsBytes :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_as_bytes') } }
class Chalk::Target::LLVM::Node::StrCase :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Str @t2_strcase') } }
class Chalk::Target::LLVM::Node::QuoteMeta :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Str @t2_quotemeta') } }
class Chalk::Target::LLVM::Node::IsAscii :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('i1 @t2_is_ascii') } }
class Chalk::Target::LLVM::Node::StrLen :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = extractvalue %Str ' . $self->inputs->[0]->name . ', 1' }
}
class Chalk::Target::LLVM::Node::SlotLength :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_slot_length') } }
class Chalk::Target::LLVM::Node::Join :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Str @t2_join') } }
class Chalk::Target::LLVM::Node::Substr :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_substr') } }
class Chalk::Target::LLVM::Node::SubstrRep :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_substr_rep') } }
class Chalk::Target::LLVM::Node::Index :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('i64 @t2_index') } }

class Chalk::Target::LLVM::Node::Chr :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_chr_slot') } }
class Chalk::Target::LLVM::Node::PackC :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Str @t2_pack_c') } }
class Chalk::Target::LLVM::Node::PackQ :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Str @t2_pack_q') } }
class Chalk::Target::LLVM::Node::PackDouble :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Str @t2_pack_double') } }
class Chalk::Target::LLVM::Node::Ord :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('i64 @t2_ord') } }
# A string constant with a character past 0xFF: its UTF-8, tagged so.
class Chalk::Target::LLVM::Node::ConstUtf8 :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Slot @t2_const_utf8(' . $self->_cstr( $self->attr->{value}, $self->attr->{id} ) . ')' }
}
# utf8::encode of @_'s one alias, in place (msg: as Utf8Decode's).
class Chalk::Target::LLVM::Node::Utf8Encode :isa(Chalk::Target::LLVM::Node) {
    method to_ll () {
        my %a = $self->attr->%*;
        return $self->name . ' = call %Slot @t2_utf8_encode(' . $self->_args($self->inputs->@*) . ', ' . $self->_cstr($a{msg}, $a{id}) . ')';
    }
}
# utf8::decode of @_'s one alias, in place: perl's true or false (msg: where, for a read-only one's die).
class Chalk::Target::LLVM::Node::Utf8Decode :isa(Chalk::Target::LLVM::Node) {
    method to_ll () {
        my %a = $self->attr->%*;
        return $self->name . ' = call %Slot @t2_utf8_decode(' . $self->_args($self->inputs->@*) . ', ' . $self->_cstr($a{msg}, $a{id}) . ')';
    }
}
class Chalk::Target::LLVM::Node::StrRev :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Slot @t2_strrev') } }
class Chalk::Target::LLVM::Node::Repeat :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Str @t2_repeat') } }
class Chalk::Target::LLVM::Node::Fmt :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Str @t2_fmt') } }

class Chalk::Target::LLVM::Node::FormField :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Str @t2_form_field(' . $self->_args($self->inputs->@*) . ', i1 ' . ( $self->attr->{right} ? 1 : 0 ) . ')' }
}
class Chalk::Target::LLVM::Node::RTrim :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Str @t2_rtrim') } }

class Chalk::Target::LLVM::Node::Chomp :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Str @t2_chomp(' . $self->_args($self->inputs->@*) . ', i1 ' . ( $self->attr->{chop} ? 1 : 0 ) . ')' }
}
class Chalk::Target::LLVM::Node::ChompN :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call i64 @t2_chomp_n(' . $self->_args($self->inputs->@*) . ', i1 ' . ( $self->attr->{chop} ? 1 : 0 ) . ')' }
}
class Chalk::Target::LLVM::Node::ChopChar :isa(Chalk::Target::LLVM::Node) { method to_ll () { $self->_call('%Str @t2_chop_char') } }
class Chalk::Target::LLVM::Node::UnpackFloat :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call double @t2_unpack_float(%Str ' . $self->inputs->[0]->name . ', i64 ' . $self->attr->{w} . ')' }
}
class Chalk::Target::LLVM::Node::UnpackInt :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call i64 @t2_unpack_int(%Str ' . $self->inputs->[0]->name . ', i64 8)' }
}
class Chalk::Target::LLVM::Node::UnpackHex :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Str @t2_unpack_hex(%Str ' . $self->inputs->[0]->name . ', i64 ' . $self->attr->{n} . ')' }
}
class Chalk::Target::LLVM::Node::UnpackC :isa(Chalk::Target::LLVM::Node) {
    method to_ll () { $self->name . ' = call %Array* @t2_unpack_c(%Str ' . $self->inputs->[0]->name . ', i64 ' . $self->attr->{n} . ')' }
}

1;
