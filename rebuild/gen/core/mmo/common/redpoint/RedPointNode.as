// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py, as a stub (its code needs what the 2014 client lacks).
package mmo.common.redpoint
{

   public class RedPointNode
   {
      internal var parent:Vector.<RedPointNode>;
      internal var children:Vector.<RedPointNode>;
      internal var id:int;
      internal var groupId:int;
      internal var parentId:int;
      public function RedPointNode()
      {
         
      }
      public function updateData(param1:* = null) : *
      {
         return null;
      }
      public function setParentId(param1:int) : void
      {
         
      }
      public function updateRed(param1:Boolean) : Boolean
      {
         return false;
      }
      public function updateRedByChildren(param1:Boolean) : Boolean
      {
         return false;
      }
      public function isShowRed() : Boolean
      {
         return false;
      }
   }
}
