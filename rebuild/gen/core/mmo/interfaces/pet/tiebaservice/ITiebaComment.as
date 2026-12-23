// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.tiebaservice
{
   public interface ITiebaComment
   {
      
      function get groupId() : int;
      
      function get title() : String;
      
      function get content() : String;
      
      function get authorId() : int;
      
      function get authorUserName() : String;
      
      function get authorNickName() : String;
      
      function get authorClothesInfo() : String;
      
      function get authorMaxGoodNum() : int;
      
      function get timestamp() : Number;
      
      function get goodNum() : int;
      
      function hasGivenMyGood() : Boolean;
   }
}

