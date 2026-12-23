// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.chat
{
   import com.fairygui.GComponent;
   import com.fairygui.GLoader;
   import com.fairygui.GMovieClip;
   import com.fairygui.GObject;
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   
   public final class ChatMaterialAnimation
   {
      
      public function ChatMaterialAnimation()
      {
         super();
      }
      
      public static function setNativeActive(param1:DisplayObject, param2:Boolean) : void
      {
         var _loc4_:MovieClip = null;
         var _loc5_:int = 0;
         if(param1 is MovieClip)
         {
            _loc4_ = param1 as MovieClip;
            if(param2 && _loc4_.totalFrames > 1)
            {
               _loc4_.play();
            }
            else
            {
               _loc4_.stop();
            }
         }
         var _loc3_:DisplayObjectContainer = param1 as DisplayObjectContainer;
         if(_loc3_ != null)
         {
            _loc5_ = 0;
            while(_loc5_ < _loc3_.numChildren)
            {
               setNativeActive(_loc3_.getChildAt(_loc5_),param2);
               _loc5_++;
            }
         }
      }
      
      public static function setFairyActive(param1:GObject, param2:Boolean) : void
      {
         var _loc3_:GComponent = null;
         var _loc4_:int = 0;
         if(param1 is GLoader)
         {
            GLoader(param1).playing = param2;
         }
         else if(param1 is GMovieClip)
         {
            GMovieClip(param1).playing = param2;
         }
         if(param1 is GComponent)
         {
            _loc3_ = param1 as GComponent;
            _loc4_ = 0;
            while(_loc4_ < _loc3_.numChildren)
            {
               setFairyActive(_loc3_.getChildAt(_loc4_),param2);
               _loc4_++;
            }
         }
         setNativeActive(param1.displayObject,param2);
      }
   }
}

