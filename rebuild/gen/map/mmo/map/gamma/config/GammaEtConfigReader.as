// LATER: decompiled from the live map/map_service.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.map.gamma.config
{
   import flash.utils.getDefinitionByName;
   import mmo.map.gamma.define.GammaEtInfo;
   
   public class GammaEtConfigReader
   {
      
      private static var _inst:GammaEtConfigReader;
      
      private var _allSceneObjectMapBySceneName:Object;
      
      private var _sceneObjList:Array = ["newactivitysceneobjectconfig"];
      
      public function GammaEtConfigReader()
      {
         super();
         this.parseSceneObjectConfig();
      }
      
      public static function get instance() : GammaEtConfigReader
      {
         return _inst = _inst || new GammaEtConfigReader();
      }
      
      public function getSceneObjectListBySceneName(param1:String) : Array
      {
         var _loc2_:Array = null;
         if(this._allSceneObjectMapBySceneName.hasOwnProperty(param1))
         {
            _loc2_ = this._allSceneObjectMapBySceneName[param1];
            return _loc2_.concat();
         }
         return [];
      }
      
      public function getSceneObjectInfoByEtName(param1:String, param2:String) : GammaEtInfo
      {
         var _loc3_:GammaEtInfo = null;
         var _loc4_:Array = this.getSceneObjectListBySceneName(param1);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_.length)
         {
            _loc3_ = _loc4_[_loc5_];
            if(_loc3_.name == param2)
            {
               return _loc3_;
            }
            _loc5_++;
         }
         return null;
      }
      
      private function parseSceneObjectConfig() : void
      {
         var _loc1_:String = null;
         var _loc2_:XML = null;
         var _loc3_:XMLList = null;
         var _loc4_:XML = null;
         var _loc5_:String = null;
         this._allSceneObjectMapBySceneName = {};
         for each(_loc1_ in this._sceneObjList)
         {
            _loc2_ = this.getXml(_loc1_);
            _loc3_ = _loc2_.scene;
            for each(_loc4_ in _loc3_)
            {
               _loc5_ = _loc4_.@name;
               this._allSceneObjectMapBySceneName[_loc5_] = this.buildSceneObjectList(_loc4_.s,_loc5_);
            }
         }
      }
      
      private function buildSceneObjectList(param1:XMLList, param2:String) : Array
      {
         var _loc3_:Array = null;
         var _loc4_:XML = null;
         var _loc5_:GammaEtInfo = null;
         var _loc6_:* = 0;
         if(this._allSceneObjectMapBySceneName[param2] != null)
         {
            _loc3_ = this._allSceneObjectMapBySceneName[param2];
         }
         else
         {
            _loc3_ = [];
         }
         for each(_loc4_ in param1)
         {
            if(!(_loc4_.@name == undefined || _loc4_.@name == ""))
            {
               _loc6_ = int(_loc3_.length - 1);
               while(_loc6_ >= 0)
               {
                  _loc5_ = _loc3_[_loc6_];
                  if(_loc5_.name == _loc4_.@name)
                  {
                     _loc3_.splice(_loc6_,1);
                     break;
                  }
                  _loc6_--;
               }
               _loc5_ = new GammaEtInfo(_loc4_,param2);
               _loc3_.push(_loc5_);
            }
         }
         return _loc3_;
      }
      
      private function getXml(param1:String) : XML
      {
         var _loc2_:Class = getDefinitionByName("mmo.config.DocClass") as Class;
         return new XML(_loc2_[param1]);
      }
   }
}

