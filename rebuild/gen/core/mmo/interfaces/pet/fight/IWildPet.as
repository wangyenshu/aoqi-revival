// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.pet.fight
{
   import flash.display.Sprite;
   import flash.geom.Point;
   import mmo.interfaces.IInitService;
   
   public interface IWildPet extends IInitService
   {
      
      function generatePet() : void;
      
      function generatePetsAtCurrentScene(param1:String, param2:int, param3:Point, param4:Function, param5:Object, param6:String = "") : Sprite;
      
      function setPetsInvisible() : void;
      
      function setPetsVisible() : void;
      
      function dispose() : void;
   }
}

