// LATER: decompiled from the live newactivity/newactivityservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.newactivity.arrow
{
   import flash.geom.Point;
   
   public class NewActivityArrowInfo
   {
      
      public var sceneName:String;
      
      public var pt:Point;
      
      public var rotation:Number;
      
      public var layer:String;
      
      public function NewActivityArrowInfo(param1:String, param2:Point, param3:Number, param4:String = "foreground")
      {
         super();
         this.sceneName = param1;
         this.pt = param2;
         this.rotation = param3;
         this.layer = param4;
      }
   }
}

