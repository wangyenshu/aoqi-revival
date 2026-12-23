// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.hittest.checker
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.geom.Point;
   import mmo.common.DisplayUtil;
   
   public class RegPointChecker implements IBumpChecker
   {
      
      private static var instance:RegPointChecker;
      
      public function RegPointChecker()
      {
         super();
      }
      
      public static function getInstance() : IBumpChecker
      {
         if(instance == null)
         {
            instance = new RegPointChecker();
         }
         return instance;
      }
      
      public function check(param1:DisplayObject, param2:DisplayObject) : Boolean
      {
         var _loc3_:Point = null;
         var _loc4_:BitmapData = null;
         if(param1 is Bitmap)
         {
            _loc3_ = DisplayUtil.localToLocal(param2.parent,param1,new Point(param2.x,param2.y));
            _loc4_ = (param1 as Bitmap).bitmapData;
            return _loc4_.getPixel(_loc3_.x,_loc3_.y) != 0 ? true : false;
         }
         _loc3_ = param2.localToGlobal(new Point());
         return param1.hitTestPoint(_loc3_.x,_loc3_.y,true);
      }
   }
}

