// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import com.fairygui.GComponent;
   import com.fairygui.GObject;
   import com.greensock.TweenLite;
   import com.greensock.easing.Linear;
   import com.greensock.easing.Quad;
   
   public class UIEffectUtils
   {
      
      public function UIEffectUtils()
      {
         super();
      }
      
      internal static function optValue(param1:Object, param2:*, param3:*) : *
      {
         var _loc4_:* = undefined;
         var _loc5_:Array = null;
         var _loc6_:int = 0;
         if(param1 == null)
         {
            return param3;
         }
         if(param2 is String)
         {
            return param1.hasOwnProperty(param2) && param1[param2] != null ? param1[param2] : param3;
         }
         if(param2 is Array)
         {
            _loc4_ = param1;
            _loc5_ = param2;
            _loc6_ = 0;
            while(_loc6_ < _loc5_.length)
            {
               if(!(Boolean(_loc4_.hasOwnProperty(_loc5_[_loc6_])) && _loc4_[_loc5_[_loc6_]] != null))
               {
                  return param3;
               }
               _loc4_ = _loc4_[_loc5_[_loc6_]];
               _loc6_++;
            }
            return _loc4_;
         }
         throw new Error("key only support String or Array.");
      }
      
      public static function addBreathEffect(param1:GObject, param2:Object = null) : void
      {
         var alpha:* = undefined;
         var minScale:* = undefined;
         var maxScale:* = undefined;
         var duration:* = undefined;
         var rotation:* = undefined;
         var doIt:Function = null;
         var item:GObject = param1;
         var params:Object = param2;
         params ||= {};
         UIEffectUtils.clearBreathEffect(item);
         alpha = optValue(params,"alpha",0.1);
         minScale = optValue(params,"minScale",0.9);
         maxScale = optValue(params,"maxScale",1.04);
         duration = optValue(params,"duration",1.63);
         rotation = optValue(params,"rotation",null);
         doIt = function():void
         {
            if(item.isDisposed)
            {
               return;
            }
            if(rotation != null)
            {
               item.rotation = 0;
               TweenLite.to(item,duration - 0.1,{
                  "overwrite":0,
                  "rotation":rotation,
                  "ease":Linear.easeNone
               });
            }
            item.alpha = alpha;
            TweenLite.to(item,duration * 0.5,{
               "overwrite":0,
               "alpha":1,
               "ease":Linear.easeNone,
               "onComplete":function():*
               {
                  if(item.isDisposed)
                  {
                     return;
                  }
                  TweenLite.to(item,duration * 0.3,{
                     "overwrite":0,
                     "alpha":alpha,
                     "ease":Linear.easeNone,
                     "delay":duration * 0.2
                  });
               }
            });
            item.setScale(minScale,minScale);
            TweenLite.to(item,duration - 0.1,{
               "overwrite":0,
               "scaleX":maxScale,
               "scaleY":maxScale,
               "ease":Quad.easeIn,
               "onComplete":function():*
               {
                  if(item.isDisposed)
                  {
                     return;
                  }
                  TweenLite.to(item,0.1,{"onComplete":doIt});
               }
            });
         };
         doIt();
      }
      
      public static function addBreathEffect2(param1:GObject, param2:Object = null) : void
      {
         var alpha:* = undefined;
         var minScale:* = undefined;
         var maxScale:* = undefined;
         var duration:* = undefined;
         var duplicateItem:GObject = null;
         var doIt:Function = null;
         var item:GObject = param1;
         var params:Object = param2;
         params ||= {};
         if(item.isDisposed)
         {
            return;
         }
         UIEffectUtils.clearBreathEffect(item);
         alpha = optValue(params,"alpha",0);
         minScale = optValue(params,"minScale",0.8);
         maxScale = optValue(params,"maxScale",1.19);
         duration = optValue(params,"duration",1.3);
         duplicateItem = params["duplicateItem"];
         if(!duplicateItem)
         {
            duplicateItem = item.parent.getChild("$effect_duplicateItem");
            if(!duplicateItem)
            {
               duplicateItem = item.packageItem.owner.createObject(item.packageItem.name);
               item.parent.addChildAt(duplicateItem,item.parent.getChildIndex(item));
               duplicateItem.setPivot(item.pivotX,item.pivotY,item.pivotAsAnchor);
               duplicateItem.setSize(item.width,item.height);
               duplicateItem.setScale(item.scaleX,item.scaleY);
               duplicateItem.touchable = item.touchable;
               duplicateItem.setXY(item.x,item.y);
            }
         }
         duplicateItem.visible = true;
         duplicateItem.name = "$effect_duplicateItem";
         doIt = function():void
         {
            if(Boolean(item.isDisposed) || Boolean(duplicateItem.isDisposed))
            {
               return;
            }
            duplicateItem.alpha = alpha;
            duplicateItem.setScale(minScale,minScale);
            TweenLite.to(duplicateItem,duration * 0.7,{
               "scaleX":1,
               "scaleY":1,
               "alpha":1,
               "delay":duration * 0.3,
               "ease":Linear.easeNone
            });
            item.alpha = 1;
            item.setScale(1,1);
            TweenLite.to(item,duration,{
               "scaleX":maxScale,
               "scaleY":maxScale,
               "alpha":alpha,
               "ease":Linear.easeNone,
               "onComplete":doIt
            });
         };
         doIt();
      }
      
      public static function addTurnRoundEffect(param1:*, param2:Object = null) : void
      {
         var doIt:Function = null;
         var item:* = param1;
         var params:Object = param2;
         params ||= {};
         UIEffectUtils.clearTurnRoundEffect(item);
         doIt = function():void
         {
            if(Boolean(item.isDisposed))
            {
               return;
            }
            item.rotation = 0;
            TweenLite.to(item,Number(params["duration"]) || 30,{
               "rotation":360,
               "ease":Linear.easeNone,
               "onComplete":doIt
            });
         };
         doIt();
      }
      
      public static function clearTurnRoundEffect(param1:GObject) : void
      {
         TweenLite.killTweensOf(param1);
         param1.rotation = 0;
      }
      
      public static function clearBreathEffect(param1:GObject) : void
      {
         TweenLite.killTweensOf(param1);
         param1.setScale(1,1);
         param1.alpha = 1;
         param1.rotation = 0;
         var _loc2_:GObject = param1.parent.getChild("$effect_duplicateItem");
         if(Boolean(_loc2_))
         {
            TweenLite.killTweensOf(_loc2_);
            _loc2_.visible = false;
            _loc2_.setScale(1,1);
            _loc2_.alpha = 1;
            _loc2_.rotation = 0;
         }
      }
      
      public static function addRunLineEffect(param1:GComponent) : void
      {
         var spMask:* = undefined;
         var maxX:Number = NaN;
         var doIt:Function = null;
         var item:GComponent = param1;
         TweenLite.killTweensOf(item);
         spMask = item.getChild("spMask");
         maxX = item.width - spMask.width;
         spMask.x = 0;
         doIt = function():void
         {
            if(item.isDisposed)
            {
               return;
            }
            TweenLite.to(spMask,3,{
               "x":maxX,
               "ease":Linear.easeNone,
               "onComplete":function():*
               {
                  if(item.isDisposed)
                  {
                     return;
                  }
                  TweenLite.to(spMask,3,{
                     "x":0,
                     "ease":Linear.easeNone,
                     "onComplete":doIt
                  });
               }
            });
         };
         doIt();
      }
      
      public static function setButtonEffect(param1:*, param2:Boolean) : void
      {
         var _loc3_:GComponent = null;
         if(param2)
         {
            DisplayUtil.addEffect(param1);
            _loc3_ = param1.getChild(DisplayUtil.BTN_EFFECT);
            addBreathEffect2(_loc3_,{"minScale":0.9});
         }
         else
         {
            DisplayUtil.removeEffect(param1);
         }
      }
   }
}

