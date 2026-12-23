// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.initsceneobject
{
   import com.adobe.utils.StringUtil;
   import flash.display.Sprite;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.loader.common.datastructures.HashMap;
   
   public class InitSceneObject
   {
      
      public static var MovieClipPrefix:String = "mc";
      
      public static var TextFieldPrefix:String = "txt";
      
      private var _container:Sprite;
      
      private var _sceneObjectMap:HashMap;
      
      private var _txtResList:Array;
      
      public function InitSceneObject(param1:Sprite)
      {
         super();
         this._container = param1;
         this._sceneObjectMap = new HashMap();
         this._txtResList = [];
      }
      
      public function disposeSceneObject() : void
      {
         this._sceneObjectMap.eachValue(function(param1:InitSceneObjUnit):void
         {
            param1.diposeSenceUnit();
         });
         this._sceneObjectMap.clear();
         this._sceneObjectMap = null;
      }
      
      public function initSceneObject() : void
      {
         var _loc2_:* = undefined;
         var _loc1_:int = 0;
         while(_loc1_ < this._container.numChildren)
         {
            _loc2_ = this._container.getChildAt(_loc1_);
            if(_loc2_ is Sprite)
            {
               this.checkAndBuildDisplayObject(_loc2_);
            }
            _loc1_++;
         }
      }
      
      private function remvoeAllTxtRes() : void
      {
         var _loc1_:TextField = null;
         for each(_loc1_ in this._txtResList)
         {
            DisplayUtil.stopAndRemove(_loc1_);
         }
      }
      
      private function checkAndBuildDisplayObject(param1:Sprite) : Boolean
      {
         var _loc2_:String = param1.name;
         if(StringUtil.isNullOrEmpty(_loc2_))
         {
            return false;
         }
         var _loc3_:Array = _loc2_.split("_");
         var _loc4_:String = _loc3_[InitSceneObjectConfig.Index_PrefixName];
         if(!this.checkNamePrefix(_loc4_))
         {
            return false;
         }
         var _loc5_:String = _loc3_[InitSceneObjectConfig.Index_ActivityName];
         if(!this.checkActivityName(_loc5_))
         {
            return false;
         }
         this.buildInitSceneObj(param1,_loc5_);
         return true;
      }
      
      private function buildInitSceneObj(param1:Sprite, param2:String) : void
      {
         var _loc3_:TextField = this._container[TextFieldPrefix + "_" + param2];
         _loc3_.visible = false;
         var _loc4_:InitSceneObjUnit = new InitSceneObjUnit(param2,_loc3_.text,param1);
         this._sceneObjectMap.add(param2,_loc4_);
         this._txtResList.push(_loc3_);
      }
      
      private function checkNamePrefix(param1:String) : Boolean
      {
         if(Boolean(StringUtil.isNullOrEmpty(param1)) || param1 != MovieClipPrefix)
         {
            return false;
         }
         return true;
      }
      
      private function checkActivityName(param1:String) : Boolean
      {
         var _loc2_:TextField = this._container[TextFieldPrefix + "_" + param1];
         if(Boolean(StringUtil.isNullOrEmpty(param1)) || _loc2_ == null)
         {
            return false;
         }
         return true;
      }
      
      private function checkHandle(param1:String) : Boolean
      {
         if(Boolean(StringUtil.isNullOrEmpty(param1)) || !InitSceneHandleTypes.hasThehandleName(param1))
         {
            return false;
         }
         return true;
      }
   }
}

