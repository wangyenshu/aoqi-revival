// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.buyothercloth
{
   import mmo.interfaces.IService;
   
   public interface IBuyOtherClothService extends IService
   {
      
      function showBuyOtherClothPanel(param1:String) : void;
      
      function getGainMethod(param1:int) : String;
      
      function handleGetClothes(param1:int) : void;
   }
}

