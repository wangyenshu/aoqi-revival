// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.arrow
{
   import flash.geom.Point;
   
   public class ArrowInfo
   {
      
      public var sceneName:String;
      
      public var pt:Point;
      
      public var rotation:Number;
      
      public var layer:String;
      
      public function ArrowInfo(param1:String, param2:Point, param3:Number, param4:String)
      {
         super();
         this.sceneName = param1;
         this.pt = param2;
         this.rotation = param3;
         this.layer = param4;
      }
   }
}

