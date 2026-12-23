// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.buymaterial
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IBuyMaterialService extends IInitService
   {
      
      function buySingleMaterial(param1:int, param2:int, param3:int, param4:int = -1, param5:int = -1) : int;
      
      function buyMulMaterial(param1:String, param2:int = -1, param3:int = -1) : int;
      
      function showBuySingleMaterialPanel(param1:int, param2:int, param3:int = 1, param4:Sprite = null, param5:int = -1, param6:Function = null, param7:Object = null, param8:Function = null, param9:Object = null) : void;
      
      function showBuyMulClothMaterialPanel(param1:Array, param2:Sprite = null, param3:Function = null, param4:Object = null) : Boolean;
      
      function buyBatchMaterials(param1:Array, param2:Sprite = null) : Boolean;
   }
}

