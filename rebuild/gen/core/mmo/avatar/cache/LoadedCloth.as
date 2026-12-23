// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.cache
{
   import flash.display.Sprite;
   import flash.events.EventDispatcher;
   import flash.system.ApplicationDomain;
   import mmo.common.callback.CallbackInfo;
   import mmo.common.event.EnterFrameManager;
   import mmo.interfaces.material.clothes.Clothes;
   import mmo.interfaces.material.clothes.ClothesParts;
   
   public class LoadedCloth extends EventDispatcher
   {
      
      public static const onCached:String = "onCached";
      
      private static const PART_POSTFIX:String = "_C";
      
      private var cloth:Clothes;
      
      private var loadDomain:ApplicationDomain;
      
      private var partBitmapList:Array = [];
      
      private var callbackInfo:CallbackInfo;
      
      private var partIndex:int = -1;
      
      public function LoadedCloth(param1:Clothes, param2:ApplicationDomain)
      {
         super();
         this.cloth = param1;
         this.loadDomain = param2;
      }
      
      public function cache(param1:Function, param2:*) : void
      {
         this.callbackInfo = new CallbackInfo(null,param1,param2);
         this.chacheNextPart();
      }
      
      private function chacheNextPart() : void
      {
         if(this.partIndex == this.cloth.parts.length - 1)
         {
            this.onChached();
            return;
         }
         EnterFrameManager.instance.registerNextFrame(this.nextFrameChache);
      }
      
      private function nextFrameChache() : void
      {
         ++this.partIndex;
         var _loc1_:ClothesParts = this.cloth.parts[this.partIndex];
         var _loc2_:Sprite = this.getPartMc(_loc1_,this.loadDomain);
         if(_loc2_ == null)
         {
            return;
         }
         EnterFrameManager.instance.registerNextFrame(this.doCache,[_loc2_]);
      }
      
      private function doCache(param1:Sprite) : void
      {
         if(param1.numChildren <= 0)
         {
            this.chacheNextPart();
            return;
         }
         var _loc2_:ClothesParts = this.cloth.parts[this.partIndex];
         var _loc3_:ClothPartBitmap = new ClothPartBitmap(this.cloth,_loc2_,this.loadDomain);
         _loc3_.cache(param1,new CallbackInfo(null,this.onPartCached,this));
      }
      
      private function onPartCached(param1:ClothPartBitmap) : void
      {
         this.partBitmapList.push(param1);
         this.chacheNextPart();
      }
      
      private function onChached() : void
      {
         var _loc1_:ClothBitmap = new ClothBitmap(this.cloth,this.partBitmapList);
         this.callbackInfo.apply([_loc1_]);
         this.cloth = null;
         this.loadDomain = null;
         this.partBitmapList = null;
         this.callbackInfo.dispose();
         this.callbackInfo = null;
      }
      
      private function getPartMc(param1:ClothesParts, param2:ApplicationDomain) : Sprite
      {
         var _loc3_:String = param1.clothesNo + PART_POSTFIX;
         if(!param2.hasDefinition(_loc3_))
         {
            return new Sprite();
         }
         var _loc4_:Class = param2.getDefinition(_loc3_) as Class;
         return Sprite(new _loc4_());
      }
   }
}

