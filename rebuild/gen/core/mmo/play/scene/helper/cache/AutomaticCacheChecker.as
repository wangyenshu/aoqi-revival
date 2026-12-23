// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.helper.cache
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.display.Sprite;
   import flash.utils.getQualifiedClassName;
   import mmo.common.DisplayUtil;
   
   public class AutomaticCacheChecker
   {
      
      private static var _instance:AutomaticCacheChecker;
      
      public function AutomaticCacheChecker()
      {
         super();
      }
      
      public static function getInstance() : AutomaticCacheChecker
      {
         if(_instance == null)
         {
            _instance = new AutomaticCacheChecker();
         }
         return _instance;
      }
      
      public function check(param1:DisplayObject, param2:int) : Boolean
      {
         var _loc9_:DisplayObject = null;
         var _loc10_:CacheObjectProxy = null;
         var _loc11_:MovieClip = null;
         if(param2 > 0 && param1.name.indexOf("instance") < 0)
         {
            return false;
         }
         var _loc3_:String = getQualifiedClassName(param1);
         if(_loc3_ == "flash.display::Shape" || _loc3_ == "flash.display::Bitmap")
         {
            return true;
         }
         if(param2 > 0 && _loc3_.indexOf("flash.") < 0)
         {
            return false;
         }
         if(param1 is SimpleButton)
         {
            return false;
         }
         if(!(param1 is DisplayObjectContainer))
         {
            return true;
         }
         var _loc4_:DisplayObjectContainer = param1 as DisplayObjectContainer;
         var _loc5_:int = _loc4_.numChildren;
         var _loc6_:Vector.<CacheObjectProxy> = new Vector.<CacheObjectProxy>(_loc5_,true);
         var _loc7_:Boolean = false;
         var _loc8_:int = 0;
         while(_loc8_ < _loc5_)
         {
            _loc9_ = _loc4_.getChildAt(_loc8_);
            if(_loc9_ != null)
            {
               _loc10_ = new CacheObjectProxy(_loc9_);
               _loc10_.isStatic = this.check(_loc9_,param2 + 1);
               _loc6_[_loc8_] = _loc10_;
               if(!_loc10_.isStatic)
               {
                  _loc7_ = true;
               }
            }
            _loc8_++;
         }
         if(_loc4_ is MovieClip)
         {
            _loc11_ = _loc4_ as MovieClip;
            if(_loc11_.totalFrames > 1)
            {
               return false;
            }
         }
         if(_loc7_)
         {
            this.cacheChildren(_loc6_);
            _loc4_.mouseEnabled = false;
            return false;
         }
         if(param2 == 0)
         {
            this.cacheChildren(_loc6_);
         }
         return true;
      }
      
      private function cacheChildren(param1:Vector.<CacheObjectProxy>) : void
      {
         var _loc5_:CacheObjectProxy = null;
         var _loc6_:CacheObjectProxy = null;
         var _loc7_:int = 0;
         var _loc2_:Sprite = null;
         var _loc3_:int = 0;
         var _loc4_:int = int(param1.length);
         while(_loc3_ < _loc4_)
         {
            _loc5_ = param1[_loc3_];
            if(_loc5_ != null)
            {
               if(!_loc5_.isStatic)
               {
                  if(_loc2_ != null)
                  {
                     DisplayUtil.replaceAsBitmap(_loc2_);
                     _loc2_ = null;
                  }
               }
               else if(_loc2_ != null)
               {
                  _loc2_.addChild(_loc5_.displayObject);
               }
               else if(_loc3_ == _loc4_ - 1)
               {
                  DisplayUtil.replaceAsBitmap(_loc5_.displayObject);
               }
               else
               {
                  _loc6_ = param1[_loc3_ + 1];
                  if(_loc6_.isStatic)
                  {
                     _loc2_ = new Sprite();
                     _loc7_ = _loc5_.displayObject.parent.getChildIndex(_loc5_.displayObject);
                     _loc5_.displayObject.parent.addChildAt(_loc2_,_loc7_);
                     _loc2_.addChild(_loc5_.displayObject);
                  }
                  else
                  {
                     DisplayUtil.replaceAsBitmap(_loc5_.displayObject);
                  }
               }
            }
            _loc3_++;
         }
      }
   }
}

