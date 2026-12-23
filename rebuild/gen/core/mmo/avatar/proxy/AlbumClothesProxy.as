// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.proxy
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   import mmo.common.loader.LoadResUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.clothes.Clothes;
   import mmo.interfaces.material.clothes.ClothesParts;
   import mmo.interfaces.material.clothes.ClothesSuit;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.material.clothes.UserClothes;
   import mmo.loader.common.datastructures.HashMap;
   
   public class AlbumClothesProxy
   {
      
      private static const COMBINED_PART_CLS_PREFIX:String = "combinedpart.";
      
      private static const FILE_PATH:String = "skinview/";
      
      private static const EFFECT_FILE_PATH:String = "skinvieweffect/";
      
      private static const SPRITE_TYPE:String = "_B";
      
      private static const EFFECT_SPRITE_TYPE:String = "_BE";
      
      private var _clothesService:IClothesService = ServiceContainer.instance.getService("ClothesService") as IClothesService;
      
      private var _domain:ApplicationDomain;
      
      private var _clothes:UserClothes;
      
      private var _skinList:HashMap;
      
      private var _effectSuit:Array;
      
      private var _isInEffectSuit:Boolean;
      
      public function AlbumClothesProxy(param1:UserClothes, param2:ApplicationDomain, param3:Array = null, param4:Function = null)
      {
         var _loc5_:ClothesParts = null;
         super();
         this._clothes = param1;
         this._domain = param2;
         if(param3 == null)
         {
            this._effectSuit = [];
         }
         else
         {
            this._effectSuit = param3;
         }
         this._isInEffectSuit = this.isInEffectSuit();
         this._skinList = new HashMap();
         for each(_loc5_ in (this._clothes.material as Clothes).parts)
         {
            this._skinList.add(_loc5_.clothesPos,new Sprite());
         }
         this.loadUserClothes(this._clothes,param4);
      }
      
      public function get clothes() : UserClothes
      {
         return this._clothes;
      }
      
      public function get skinList() : HashMap
      {
         return this._skinList;
      }
      
      private function loadUserClothes(param1:UserClothes, param2:Function) : void
      {
         var filePath:String = null;
         var nameList:Array = null;
         var part:ClothesParts = null;
         var loadClothesParts:Function = null;
         var typeName:String = null;
         var clothesInfo:UserClothes = param1;
         var downCompleteCallback:Function = param2;
         var fliePrefix:String = this._isInEffectSuit ? EFFECT_FILE_PATH : FILE_PATH;
         filePath = fliePrefix + (clothesInfo.material as Clothes).fileName;
         nameList = [];
         for each(part in (clothesInfo.material as Clothes).parts)
         {
            typeName = this._isInEffectSuit ? EFFECT_SPRITE_TYPE : SPRITE_TYPE;
            nameList.push(part.clothesNo + typeName);
         }
         loadClothesParts = function():void
         {
            var clsName:String = null;
            if(nameList.length <= 0)
            {
               if(downCompleteCallback != null)
               {
                  downCompleteCallback.apply(null,[_clothes.materialId]);
               }
               return;
            }
            clsName = nameList.pop();
            LoadResUtil.getResInDomian(filePath,clsName,function(param1:MovieClip):*
            {
               var skinNo:String;
               var clothesData:Clothes;
               var index:int;
               var clothesParts:ClothesParts;
               var container:Sprite = null;
               var effectMovieDownLoadInfo:DownLoadInfo = null;
               var skin:MovieClip = param1;
               if(skin == null)
               {
                  skin = new MovieClip();
               }
               DisplayUtil.stop(skin);
               skinNo = clsName.substr(0,clsName.indexOf("_"));
               clothesData = _clothesService.getClothesDataById(clothesInfo.material.id);
               index = parseInt(skinNo.substr(skinNo.length - 1,1));
               clothesParts = clothesData.parts[index];
               container = _skinList.getValue(clothesParts.clothesPos);
               container.name = skinNo;
               if(!checkClothesPartNeedHide(clothesParts.clothesPos))
               {
                  effectMovieDownLoadInfo = getEffectMovieDownLoadinfo(clothesParts.clothesPos);
                  if(effectMovieDownLoadInfo == null)
                  {
                     container.addChild(skin);
                     loadClothesParts();
                  }
                  else
                  {
                     LoadResUtil.getResInDomian(effectMovieDownLoadInfo.url,effectMovieDownLoadInfo.cls,function(param1:MovieClip):*
                     {
                        Sprite(param1["c"]).addChild(skin);
                        container.addChild(param1);
                        loadClothesParts();
                     },_domain,false);
                  }
               }
               else
               {
                  loadClothesParts();
               }
            },_domain,false);
         };
         loadClothesParts.apply();
      }
      
      private function getEffectMovieDownLoadinfo(param1:*) : DownLoadInfo
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         var _loc4_:Array = null;
         var _loc5_:DownLoadInfo = null;
         if(this._effectSuit.length <= 0)
         {
            return null;
         }
         loop0:
         for each(_loc2_ in this._effectSuit)
         {
            var _loc8_:int = 0;
            var _loc9_:* = AlbumSuitEffectConfig.AlbumEffectSuit[_loc2_];
            do
            {
               for each(_loc3_ in _loc9_)
               {
               }
               continue loop0;
            }
            while(_loc4_ = AlbumSuitEffectConfig.CombinedClothesPart[_loc3_], _loc4_.indexOf(param1) == -1);
            _loc5_ = new DownLoadInfo();
            _loc5_.url = EFFECT_FILE_PATH + _loc3_ + "/" + _loc3_ + _loc2_;
            _loc5_.cls = COMBINED_PART_CLS_PREFIX + _loc3_ + _loc2_;
            return _loc5_;
         }
         return null;
      }
      
      private function checkClothesPartNeedHide(param1:int) : Boolean
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         var _loc4_:Array = null;
         for each(_loc2_ in this._effectSuit)
         {
            _loc3_ = AlbumSuitEffectConfig.AlbumEffectSuitHidePos[_loc2_];
            _loc4_ = AlbumSuitEffectConfig.AlbumEffectSuitHidePosDefault.concat(_loc3_);
            if(_loc4_ != null && _loc4_.indexOf(param1) != -1)
            {
               return true;
            }
         }
         return false;
      }
      
      private function isInEffectSuit() : Boolean
      {
         var _loc1_:int = 0;
         var _loc2_:ClothesSuit = null;
         if(this._effectSuit.length <= 0)
         {
            return false;
         }
         for each(_loc1_ in this._effectSuit)
         {
            _loc2_ = this._clothesService.getSuitDataById(_loc1_);
            if(_loc2_.clothesList.indexOf(this._clothes.materialId) != -1)
            {
               return true;
            }
         }
         return false;
      }
   }
}

class DownLoadInfo
{
   
   public var url:String;
   
   public var cls:String;
   
   public function DownLoadInfo()
   {
      super();
   }
}
