// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.barrage
{
   import flash.display.Sprite;
   import mmo.interfaces.IInitService;
   
   public interface IBarrageService extends IInitService
   {
      
      function getBarrage(param1:int, param2:Function, param3:String = "") : void;
      
      function addBarrage(param1:int, param2:String, param3:Function = null, param4:String = "") : void;
      
      function getInputModule(param1:int, param2:Sprite, param3:int) : ITextInput;
      
      function getBarrageCreater(param1:int, param2:int = 20) : IBarrageCreater;
      
      function getBarrageContainer(param1:IBarrageCreater, param2:int = 0) : BarrageContainerVirtual;
      
      function getRecommendModule(param1:Sprite) : IRecommendModule;
   }
}

