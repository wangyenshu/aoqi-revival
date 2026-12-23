// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.mastersystem
{
   public interface INewMasterInfo
   {
      
      function get power() : int;
      
      function get nickName() : String;
      
      function get userName() : String;
      
      function get clothes() : String;
      
      function get startPower() : int;
      
      function get extParams() : Object;
      
      function isFreeze(param1:INewMasterInfo) : Boolean;
      
      function get startDate() : Number;
   }
}

