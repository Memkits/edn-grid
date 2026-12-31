
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:init-fn 'app.main/main!) (:reload-fn 'app.main/reload!) (:target :browser)
      :modules $ []
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-about $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-about ()
            div
              {} $ :style $ {} (:padding 8)
              <> "|EDN Grid is a tool for displaying deep data. Hosted on Github: "
              a
                {} (:href |https://github.com/Memkits/edn-grid) (:target |_blank)
                <> |Memkits/edn-grid
          :schema $ quote $ Fn (-> respo.schema/Component) (:features :io :js-ffi :state)
        'comp-container $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-container (reel on-control!)
            let
                store $ :store reel
                states $ bind-states-value-op store.:states $ fn (cursor next-state)
                  app.schema/Op :states cursor $ match next-state
                    (Bool b) b
                    _ false
                page store.:page
                content store.:content
                error store.:error
                data store.:data
              div
                {} $ :style $ .merge ui/global ui/fullscreen ui/row
                comp-sidebar page
                match page
                  :home $ respo.schema/RenderNode :component $ comp-home content error
                  :grid $ respo.schema/RenderNode :element $ div
                    {} $ :style $ {} (:padding 4) (:overflow :auto)
                    match data
                      (:some value) (comp-edn-grid states value)
                      (:none)
                        comp-edn-grid states $ EdnValue :nil
                  :about $ respo.schema/RenderNode :component $ comp-about
                  _ $ respo.schema/RenderNode :element $ <> (str "|unknown: " page)
                comp-typed-reel (>> states :reel) reel ({}) on-control!
          :schema $ quote $ Fn (reel.typed/State app.schema/Op app.schema/Store)
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :io :js-ffi :state
        'comp-home $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-home (content error)
            div
              {} $ :style $ .merge ui/flex ui/row
              textarea $ {} (:value content) (:placeholder |Content)
                :style $ .merge ui/textarea ui/flex $ {} (:width 640) (:resize :none) (:font-family ui/font-code) (:flex-shrink 0) (:line-height |1.4em)
                :on-input $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn app.schema/Op $ -> Unit
                    -> Unit
                  d! $ app.schema/Op :content $ decode-map-as (:value e) 'String
              div
                {} $ :style $ {} (:padding 8)
                div ({})
                  button
                    {} (:style ui/button)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op $ -> Unit
                          -> Unit
                        match (edn:parse content)
                          (:ok data)
                            d! $ app.schema/Op :data data
                          (:err message)
                            d! $ app.schema/Op :error message
                    <> "|Parse EDN"
                  space-x 8
                  button
                    {} (:style ui/button)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op $ -> Unit
                          -> Unit
                        match (json:parse content)
                          (:ok data)
                            d! $ app.schema/Op :data $ app.schema/json->edn data
                          (:err message)
                            d! $ app.schema/Op :error message
                    <> "|Parse JSON"
                .map error $ fn (message)
                  <> message $ {} $ :color :red
          :schema $ quote $ Fn String (Option String) (-> respo.schema/Component) (:features :io :js-ffi :state)
        'comp-sidebar $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-sidebar (page)
            div
              {} $ :style $ {}
                :background-color $ hsl 0 30 40
                :color :white
              render-icon (app.schema/Page :home) :home page
              render-icon (app.schema/Page :grid) :grid page
              render-icon (app.schema/Page :about) :info page
          :schema $ quote $ Fn Tag (-> respo.schema/Component) (:features :io :js-ffi :state)
        'render-icon $ %{} 'CodeEntry
          :code $ quote $ defn render-icon (page icon-name current-page)
            div
              {}
                :style $ if
                  = (app.schema/page-tag page) current-page
                  assoc style-entry :color :white
                  , style-entry
                :on-click $ fn (e d!)
                  fn-type $ Fn respo.schema/RespoEvent
                    Fn app.schema/Op $ -> Unit
                    -> Unit
                  d! $ app.schema/Op :page page
              comp-i icon-name 14 $ hsl 400 80 80
          :schema $ quote $ Fn app.schema/Page Tag Tag (-> respo.schema/Element) (:features :io :js-ffi :state)
        'style-entry $ %{} 'CodeEntry
          :code $ quote $ def style-entry
            .merge ui/center $ {} (:font-size 32) (:height 48) (:width 40) (:cursor :pointer)
              :color $ hsl 0 0 70
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.container $ :require
          respo-ui.core :refer $ hsl
          respo-ui.core :as ui
          respo.core :refer $ defcomp >> <> div button textarea span a
          respo.comp.space :refer $ space-x
          reel.comp.reel :refer $ comp-typed-reel
          feather.core :refer $ comp-i
          app.comp.edn-grid :refer $ comp-edn-grid
          respo.hooks :refer $ bind-states-value-op
    'app.comp.edn-grid $ %{} 'FileEntry
      :defs $ {}
        'Scalar $ %{} 'CodeEntry
          :code $ quote $ defunion Scalar String Number Tag Symbol Bool
          :schema $ quote UnionDef
        'comp-data $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-data (states data)
            div ({})
              match data
                (:map m)
                  respo.schema/RenderNode :component $ comp-map states m
                (:set s)
                  respo.schema/RenderNode :component $ comp-set states s
                (:list xs)
                  respo.schema/RenderNode :component $ comp-list states xs
                (:nil)
                  respo.schema/RenderNode :element $ <> |nil $ {} (:color :red) (:margin "|0 8px")
                (:string text)
                  respo.schema/RenderNode :element $ <> (to-lispy-string text)
                    {}
                      :color $ hsl 130 80 40
                      :margin "|0 8px"
                (:number num)
                  respo.schema/RenderNode :element $ <> (str num)
                    {} (:color :blue) (:margin "|0 8px")
                (:tag tag-name)
                  respo.schema/RenderNode :element $ <> (str |: tag-name)
                    {}
                      :color $ hsl 240 80 76
                      :margin "|0 8px"
                (:symbol sym-name)
                  respo.schema/RenderNode :element $ <> sym-name $ {} (:color :red) (:margin "|0 8px")
                (:bool flag)
                  respo.schema/RenderNode :element $ <> (str flag)
                    {} $ :color :blue
          :schema $ quote $ Fn respo.schema/States EdnValue (-> respo.schema/Component) (:features :io :js-ffi :state)
        'comp-edn-grid $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-edn-grid (states data)
            div
              {} $ :style $ {} (:line-height |18px) (:font-family ui/font-code) (:font-size 12)
              comp-data (>> states :root) data
          :schema $ quote $ Fn respo.schema/States EdnValue (-> respo.schema/Component) (:features :io :js-ffi :state)
        'comp-list $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-list (states data)
            let
                folded $ use-toggle states false
              div
                {} $ :style ui/row
                div $ {}
                  :style $ {} (:padding "|2px 4px") (:cursor :pointer)
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op (-> Unit) (:features :io :state)
                      -> Unit
                      :features :io :state
                    .toggle! folded d!
                  :inner-text "|()"
                if (.on? folded)
                  div
                    {} (:style style-folded)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        .toggle! folded d!
                    <> |folded
                  respo.core/keyed->
                    {} $ :style $ {}
                      :border-left $ str "|1px solid " $ hsl 40 170 90
                      :padding "|2px 4px"
                    map-indexed data $ fn (idx child)
                      respo.core/keyed-element idx $ div ({})
                        comp-data (>> states idx) child
          :schema $ quote $ Fn respo.schema/States (List EdnValue) (-> respo.schema/Component) (:features :io :js-ffi :state)
        'comp-map $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-map (states data)
            let
                cursor $ match (get states :cursor)
                  (:some raw)
                    match
                      try-decode-map-as raw $ List app.schema/GridKey
                      (:ok c) c
                      (:err _) ([])
                  (:none) ([])
                state $ match (get states :data)
                  (:some raw)
                    match (try-decode-map-as raw Bool)
                      (:ok b) b
                      (:err _) false
                  (:none) false
              div
                {} $ :style ui/row
                div $ {}
                  :style $ {} (:padding "|2px 4px") (:cursor :pointer)
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op $ -> Unit
                      -> Unit
                    d! $ app.schema/Op :states cursor $ not state
                  :inner-text |{}
                if state
                  div
                    {} (:style style-folded)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op $ -> Unit
                          -> Unit
                        d! $ app.schema/Op :states cursor $ not state
                    <> |folded
                  respo.core/keyed->
                    {} $ :style $ {} (:display :grid) (:grid-template-columns "|1fr 100fr") (:grid-gap |0px)
                      :border-left $ str "|1px solid " $ hsl 200 80 80
                    .foldl
                      -> data (.to-list)
                        map $ fn (pair)
                          let[] (k child) pair $ let
                              key-str $ .to-edn k
                              path $ str key-str |-value
                            []
                              respo.core/keyed-element key-str $ div
                                {} $ :style $ {} (:padding "|2px 4px") (:white-space :nowrap)
                                comp-data (>> states key-str) k
                              respo.core/keyed-element path $ div
                                {} $ :style $ {} (:padding "|2px 4px")
                                comp-data (>> states path) child
                      []
                      fn (acc pair) (.concat acc pair)
          :schema $ quote $ Fn respo.schema/States (Map EdnValue EdnValue) (-> respo.schema/Component) (:features :io :js-ffi :state)
        'comp-set $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-set (states data)
            div
              {} $ :style ui/row
              div $ {}
                :style $ {} $ :padding "|2px 4px"
                :inner-text |#{}
              respo.core/keyed->
                {} $ :style $ {}
                  :border-left $ str "|1px solid " $ hsl 0 170 90
                  :padding "|2px 4px"
                map-indexed (.to-list data)
                  fn (idx child)
                    respo.core/keyed-element idx $ div ({})
                      comp-data (>> states idx) child
          :schema $ quote $ Fn respo.schema/States (Set EdnValue) (-> respo.schema/Component) (:features :io :js-ffi :state)
        'comp-vector $ %{} 'CodeEntry
          :code $ quote $ defcomp comp-vector (states data)
            let
                folded $ use-toggle states false
              div
                {} $ :style ui/row
                div $ {}
                  :style $ {} (:padding "|2px 4px") (:cursor :pointer)
                  :inner-text |[]
                  :on-click $ fn (e d!)
                    fn-type $ Fn respo.schema/RespoEvent
                      Fn app.schema/Op (-> Unit) (:features :io :state)
                      -> Unit
                      :features :io :state
                    .toggle! folded d!
                if (.on? folded)
                  div
                    {} (:style style-folded)
                      :on-click $ fn (e d!)
                        fn-type $ Fn respo.schema/RespoEvent
                          Fn app.schema/Op (-> Unit) (:features :io :state)
                          -> Unit
                          :features :io :state
                        .toggle! folded d!
                    <> |folded
                  respo.core/keyed->
                    {} $ :style $ {}
                      :border-left $ str "|1px solid " $ hsl 0 60 90
                      :padding "|2px 4px"
                    map-indexed data $ fn (idx child)
                      respo.core/keyed-component idx $ comp-data (>> states idx) child
          :schema $ quote $ Fn respo.schema/States (List EdnValue) (-> respo.schema/Component) (:features :io :js-ffi :state)
        'style-folded $ %{} 'CodeEntry
          :code $ quote $ def style-folded
            {}
              :background-color $ hsl 260 80 70
              :color :white
              :padding "|0px 6px"
              :display :inline-block
              :line-height |20px
              :height |20px
              :border-radius |2px
              :cursor :pointer
          :schema $ quote $ Map Tag respo.schema/CssValue
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.comp.edn-grid $ :require
          respo-ui.core :refer $ hsl
          respo-ui.core :as ui
          respo.core :refer $ defcomp >> list-> <> div data-states data-list->
          respo.hooks :refer $ use-toggle
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :schema $ quote Bool
        'site $ %{} 'CodeEntry
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main-fonts.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main-fonts.css) (:cdn-url |https://cos-sh.tiye.me/Memkits/edn-grid/) (:title "|EDN Grid") (:icon |http://cdn.tiye.me/logo/memkits.png) (:storage-key |edn-grid)
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*reel $ %{} 'CodeEntry
          :code $ quote $ defref *reel
            reel.typed/State :base schema/store :store schema/store :records ([]) :pointer None :stopped? false :display? false :merged? false
          :schema $ quote $ Ref (reel.typed/State schema/Op schema/Store)
        'dispatch! $ %{} 'CodeEntry
          :code $ quote $ defn dispatch! (op)
            reset! *reel $ match op
              (reel.typed/Control control) (reel.typed/apply-control app.updater/updater @*reel control)
              (app.schema/Op action)
                reel.typed/record-op app.updater/updater @*reel action (generate-id!) (js-ffi.shared/now-ms)
            render-app!
            , &unit
          :schema $ quote $ Fn schema/ResolvedOp (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry
          :code $ quote $ defn main! ()
            if dev? $ calcit.js/load-console-formatter!
            match (js-ffi.browser/storage-get |edn-grid)
              (:some raw)
                match (try-parse-cirru-edn-as raw app.schema/PersistedStore)
                  (:ok parsed)
                    dispatch! $ app.schema/Op :hydrate-storage $ schema/decode-store parsed
                  (:err message)
                    raise $ str "|Cannot restore edn-grid; existing archive is kept: " message
              (:none) &unit
            render-app!
            listen-devtools-toggle! |a $ fn () $ on-control! (reel.typed/Control :toggle)
            js-ffi.browser/add-event-listener! |beforeunload $ fn (_) (persist-storage!)
            println "|App started."
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry
          :code $ quote $ def mount-target
            .unwrap $ respo.ffi.browser/query-selector |.app
          :schema $ quote respo.dom/DomElement
        'on-control! $ %{} 'CodeEntry
          :code $ quote $ defn on-control! (control) (dispatch! control)
          :schema $ quote $ Fn reel.typed/Control (-> Unit) (:features :io :state)
        'persist-storage! $ %{} 'CodeEntry
          :code $ quote $ defn persist-storage! ()
            js-ffi.browser/storage-set! |edn-grid $ format-cirru-edn $ schema/encode-store (:store @*reel)
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry
          :code $ quote $ defn reload! () (clear-cache!)
            reset! *reel $ reel.typed/refresh app.updater/updater @*reel schema/store
            render-app!
            println "|Code updated."
            , &unit
          :schema $ quote $ Fn (-> Unit) (:features :io :state)
        'render-app! $ %{} 'CodeEntry
          :code $ quote $ defn render-app! ()
            render-with! mount-target
              fn () $ comp-container @*reel on-control!
              fn (op)
                fn-type $ Fn schema/Op (-> Unit) (:features :io :state)
                dispatch! op
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.main $ :require
          respo.core :refer $ render-with! clear-cache!
          app.comp.container :refer $ comp-container
          app.schema :as schema
          reel.util :refer $ listen-devtools-toggle!
          app.config :refer $ dev?
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'GridKey $ %{} 'CodeEntry
          :doc "|An EDN Grid state path segment, including scalar and collection keys used by fold/edit callbacks."
          :code $ quote $ defunion GridKey Tag String Number Bool Symbol (List GridKey) (Map GridKey GridKey) (Set GridKey)
          :schema $ quote UnionDef
        'Op $ %{} 'CodeEntry
          :code $ quote $ defenum Op
            :states (List app.schema/GridKey) Bool
            :content String
            :data EdnValue
            :error String
            :page app.schema/Page
            :hydrate-storage app.schema/Store
          :schema $ quote EnumDef
        'Page $ %{} 'CodeEntry
          :code $ quote $ defenum Page (:home) (:grid) (:about)
          :schema $ quote EnumDef
        'PersistedStore $ %{} 'CodeEntry
          :code $ quote $ defstruct PersistedStore (:states EdnValue) (:content String)
            :data $ Option EdnValue
            :error $ Option String
            :page Tag
          :schema $ quote StructDef
        'ResolvedOp $ %{} 'CodeEntry
          :code $ quote $ defunion ResolvedOp app.schema/Op reel.typed/Control
          :schema $ quote UnionDef
        'Store $ %{} 'CodeEntry
          :code $ quote $ defstruct Store
            :states $ Map respo.schema/CoordKey respo.schema/StateValue
            :content String
            :data $ Option EdnValue
            :error $ Option String
            :page Tag
          :schema $ quote StructDef
        'config $ %{} 'CodeEntry
          :code $ quote $ def config
            {} $ :storage |edn-grid
          :schema $ quote $ Map Tag String
        'coord-key->edn $ %{} 'CodeEntry
          :code $ quote $ defn coord-key->edn (k)
            match k
              (Tag t)
                EdnValue :tag $ to-string t
              (String s) (EdnValue :string s)
              (Number n) (EdnValue :number n)
          :schema $ quote $ Fn respo.schema/CoordKey (-> EdnValue)
        'decode-store $ %{} 'CodeEntry
          :code $ quote $ defn decode-store (persisted)
            Store :states (edn->states-map persisted.:states) :content persisted.:content :data persisted.:data :error persisted.:error :page persisted.:page
          :schema $ quote $ Fn PersistedStore (-> Store)
        'edn->coord-key $ %{} 'CodeEntry
          :code $ quote $ defn edn->coord-key (k)
            match k
              (:tag t)
                some-coord-key $ to-tag t
              (:string s) (some-coord-key s)
              (:number n) (some-coord-key n)
              _ None
          :schema $ quote $ Fn EdnValue
            -> $ Option respo.schema/CoordKey
        'edn->state-value $ %{} 'CodeEntry
          :code $ quote $ defn edn->state-value (v)
            match v
              (:bool b) (respo.schema/state-value b)
              (:number n) (respo.schema/state-value n)
              (:string s) (respo.schema/state-value s)
              (:tag t)
                respo.schema/state-value $ to-tag t
              (:symbol s)
                respo.schema/state-value $ turn-symbol s
              (:list xs)
                respo.schema/state-value $ map xs edn->state-value
              (:set xs)
                respo.schema/state-value $ map xs edn->state-value
              (:map m)
                respo.schema/state-value $ filter-map-kv m $ fn (k val)
                  fn-type $ Fn EdnValue EdnValue $ -> (MapEntryDecision respo.schema/StateValue respo.schema/StateValue)
                  MapEntryDecision :keep (edn->state-value k) (edn->state-value val)
              (:nil) (respo.schema/state-value false)
          :schema $ quote $ Fn EdnValue (-> respo.schema/StateValue)
        'edn->states-map $ %{} 'CodeEntry
          :code $ quote $ defn edn->states-map (v)
            match v
              (:map m)
                filter-map-kv m $ fn (k val)
                  fn-type $ Fn EdnValue EdnValue $ -> (MapEntryDecision respo.schema/CoordKey respo.schema/StateValue)
                  match (edn->coord-key k)
                    (:some ck)
                      MapEntryDecision :keep ck $ edn->state-value val
                    (:none) (MapEntryDecision :drop)
              _ $ {}
          :schema $ quote $ Fn EdnValue
            -> $ Map respo.schema/CoordKey respo.schema/StateValue
        'encode-store $ %{} 'CodeEntry
          :code $ quote $ defn encode-store (store)
            PersistedStore :states
              EdnValue :map $ filter-map-kv store.:states $ fn (k v)
                fn-type $ Fn respo.schema/CoordKey respo.schema/StateValue $ -> (MapEntryDecision EdnValue EdnValue)
                MapEntryDecision :keep (coord-key->edn k) (state-value->edn v)
              , :content store.:content :data store.:data :error store.:error :page store.:page
          :schema $ quote $ Fn Store (-> PersistedStore)
        'json->edn $ %{} 'CodeEntry
          :code $ quote $ defn json->edn (value)
            match value
              (:null) (EdnValue :nil)
              (:bool b) (EdnValue :bool b)
              (:number n) (EdnValue :number n)
              (:string s) (EdnValue :string s)
              (:array xs)
                EdnValue :list $ map xs json->edn
              (:object m)
                EdnValue :map $ filter-map-kv m $ fn (k v)
                  fn-type $ Fn String JsonValue $ -> (MapEntryDecision EdnValue EdnValue)
                  MapEntryDecision :keep (EdnValue :string k) (json->edn v)
          :schema $ quote $ Fn JsonValue (-> EdnValue)
        'page-tag $ %{} 'CodeEntry
          :code $ quote $ defn page-tag (page)
            match page
              (:home) :home
              (:grid) :grid
              (:about) :about
          :schema $ quote $ Fn Page (-> Tag)
        'some-coord-key $ %{} 'CodeEntry
          :code $ quote $ defn some-coord-key (k) (Some k)
          :schema $ quote $ Fn respo.schema/CoordKey
            -> $ Option respo.schema/CoordKey
        'state-value->edn $ %{} 'CodeEntry
          :code $ quote $ defn state-value->edn (v)
            match v
              (Bool b) (EdnValue :bool b)
              (Number n) (EdnValue :number n)
              (String s) (EdnValue :string s)
              (Tag t)
                EdnValue :tag $ to-string t
              (Symbol s)
                EdnValue :symbol $ to-string s
              (List xs)
                EdnValue :list $ map xs state-value->edn
              (Set xs)
                EdnValue :set $ map xs state-value->edn
              (Map m)
                EdnValue :map $ filter-map-kv m $ fn (k val)
                  fn-type $ Fn respo.schema/StateValue respo.schema/StateValue $ -> (MapEntryDecision EdnValue EdnValue)
                  MapEntryDecision :keep (state-value->edn k) (state-value->edn val)
              _ $ EdnValue :nil
          :schema $ quote $ Fn respo.schema/StateValue (-> EdnValue)
        'store $ %{} 'CodeEntry
          :code $ quote $ def store
            Store :states ({}) :content | :data None :error None :page :home
          :schema $ quote Store
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor s)
                assoc store :states $ respo.cursor/update-state-map-path store.:states cursor s
              (:content t) (assoc store :content t)
              (:data d)
                -> store
                  assoc :data $ Some d
                  assoc :error None
                  assoc :page :grid
              (:error e)
                assoc store :error $ Some e
              (:page p)
                assoc store :page $ app.schema/page-tag p
              (:hydrate-storage d) d
              _ store
          :schema $ quote $ Fn app.schema/Store app.schema/Op String Number (-> app.schema/Store)
          :tests $ []
            %{} 'TestEntry (:name |content-update)
              :code $ quote $ assert= |hello
                :content $ updater app.schema/store (app.schema/Op :content |hello) |id 0
              :tags $ #{} :unit
            %{} 'TestEntry (:name |data-navigation)
              :code $ quote $ assert= :grid
                :page $ updater app.schema/store
                  app.schema/Op :data $ EdnValue :list $ [] (EdnValue :number 1) (EdnValue :number 2)
                  , |id 0
              :tags $ #{} :unit
            %{} 'TestEntry (:name |error-update)
              :code $ quote $ assert= (Some |invalid)
                :error $ updater app.schema/store (app.schema/Op :error |invalid) |id 0
              :tags $ #{} :unit
            %{} 'TestEntry (:name |page-navigation)
              :code $ quote $ assert= :about
                :page $ updater app.schema/store
                  app.schema/Op :page $ app.schema/Page :about
                  , |id 0
              :tags $ #{} :unit
            %{} 'TestEntry (:name |fold-state-roundtrip)
              :code $ quote $ let
                  cursor $ assert-type ([] :root false) (List app.schema/GridKey)
                  folded $ updater app.schema/store (app.schema/Op :states cursor true) |fold 0
                  restored $ app.schema/decode-store $ app.schema/encode-store folded
                assert= (Some true)
                  respo.cursor/get-state-at restored.:states $ [] :root false :data
              :tags $ #{} :unit
            %{} 'TestEntry (:name |storage-hydration)
              :code $ quote $ let
                  saved $ app.schema/PersistedStore :states
                    EdnValue :map $ {}
                    , :content |saved :data
                      Some $ EdnValue :list $ [] (EdnValue :number 1) (EdnValue :number 2)
                      , :error None :page :grid
                  restored $ updater app.schema/store
                    app.schema/Op :hydrate-storage $ app.schema/decode-store saved
                    , |id 0
                assert= saved $ app.schema/encode-store restored
              :tags $ #{} :unit
      :ns $ %{} 'NsEntry $ :code
        quote $ ns app.updater
