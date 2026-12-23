// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   import mmo.interfaces.IInitService;
   
   public interface IAmountUpdateService extends IInitService
   {
      
      function getServerMaterialKey() : int;
      
      function getServerMaterialValue(param1:int) : Array;
      
      function getAddMaterialFailDatas(param1:int) : Array;
      
      function hasServerMaterialValue(param1:int) : Boolean;
      
      function getAddMaterialFailToMailDatas(param1:int) : Array;
   }
}

