// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.interacthelper
{
   public interface IBuyClothesPacker
   {
      
      function init() : void;
      
      function updateComponent() : void;
      
      function checkIsOwnAllByClothesStr(param1:String) : Boolean;
      
      function checkIsOwnByClothesId(param1:*) : Boolean;
      
      function getMultiClothesRmbPrice(param1:String, param2:Boolean) : int;
      
      function getClothesRmbPrice(param1:int, param2:Boolean) : int;
   }
}

