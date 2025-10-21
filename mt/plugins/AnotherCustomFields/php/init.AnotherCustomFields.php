<?php
global $app;
$ctx = $app->ctx;
$cfg = $app->stash('plugins_config');
foreach ($cfg as $key => $plugin) {
    if (isset($plugin['object_types'])) {
        foreach ($plugin['object_types'] as $class => $fields) {
            if (is_array($fields)) {
                foreach ($fields as $field_name => $field) {
                    if (is_array($field)) {
                        if (isset($field['acf']) && isset($field['acf']['tag'])) {
                            $data_type = $field['type'];
                            $type = $field['acf']['type'];
                            $tag = strtolower($field['acf']['tag']);
                            $a_tag = $tag;
                            if (preg_match('/^entry/', $tag)) {
                                $a_tag = preg_replace('/^entry/', 'page', $a_tag);
                            }
                            else if (preg_match('/^category/', $tag)) {
                                $a_tag = preg_replace('/^category/', 'folder', $a_tag);
                            }
                            else if (preg_match('/^blog/', $tag)) {
                                $a_tag = preg_replace('/^blog/', 'website', $a_tag);
                            }
                            $func = <<<HERE
function acf_$tag(\$args, &\$ctx) {
    return acf_field_value(\$args, \$ctx, '$class', '$field_name', '$data_type', '$type', '$key');
}
HERE;
                            eval($func);
                            $ctx->add_tag($tag, "acf_$tag");
                            if ($type == 'video' || $type == 'image' ||
                                $type == 'audio' || $type == 'file') {
                                $func = <<<HERE
function acf_${tag}_block(\$args, \$content, &\$ctx, &\$repeat) {
    return acf_field_asset(\$args, \$content, \$ctx, \$repeat, '$class', '$field_name', '$data_type', '$type', '$key');
}
HERE;
                                eval($func);
                                $ctx->add_container_tag($tag . 'asset', "acf_${tag}_block");
                            }
                            if ($type == 'select' || $type == 'radio') {
                                init_field_options($app->plugins_config[$key]['object_types'][$class][$field_name]);
                                $func = <<<HERE
function acf_${tag}_options_block(\$args, \$content, &\$ctx, &\$repeat) {
    return acf_field_options(\$args, \$content, \$ctx, \$repeat, '$key', '$class', '$field_name', '$data_type', '$type', '$key');
}
HERE;
                                eval($func);
                                $ctx->add_container_tag($tag . 'options', "acf_${tag}_options_block");
                            }
                            // child class tags
                            if ($tag != $a_tag) {
                                $func = <<<HERE
function acf_${a_tag}(\$args, &\$ctx) {
    return acf_field_value(\$args, \$ctx, '$class', '$field_name', '$data_type', '$type', '$key');
}
HERE;
                                eval($func);
                                $ctx->add_tag($a_tag, "acf_${a_tag}");
                                if ($type == 'video' || $type == 'image' ||
                                    $type == 'audio' || $type == 'file') {
                                    $func = <<<HERE
function acf_${a_tag}_block(\$args, \$content, &\$ctx, &\$repeat) {
    return acf_field_asset(\$args, \$content, \$ctx, \$repeat, '$class', '$field_name', '$data_type', '$type', '$key');
}
HERE;
                                    eval($func);
                                    $ctx->add_container_tag($a_tag . 'asset', "acf_${a_tag}_block");
                                }
                                if ($type == 'select' || $type == 'radio') {
                                    $func = <<<HERE
function acf_${a_tag}_options_block(\$args, \$content, &\$ctx, &\$repeat) {
    return acf_field_options(\$args, \$content, \$ctx, \$repeat, '$key', '$class', '$field_name', '$data_type', '$type', '$key');
}
HERE;
                                    eval($func);
                                    $ctx->add_container_tag($a_tag . 'options', "acf_${a_tag}_options_block");
                                }
                            }

                            // plugin specifig tags
                            $args = array('tag' => $tag, 'plugin_name' => $key, 'class' => $class, 'field_name' => $field_name, 'data_type' => $data_type, 'type' => $type);
                            $ctx->stash('acf_tag_install_args', $args);
                            $app->run_callbacks('acf_tag_installer', $app, $ctx);
                            if ($tag != $a_tag) {
                                $args = array('tag' => $a_tag, 'plugin_name' => $key, 'class' => $class, 'field_name' => $field_name, 'data_type' => $data_type, 'type' => $type);
                                $ctx->stash('acf_tag_install_args', $args);
                                $app->run_callbacks('acf_tag_installer', $app, $ctx);
                            }
                        }
                    }
                }
            }
        }
    }
}

function acf_field_value($args, &$ctx, $class, $field_name, $data_type, $type, $plg_name) {
    $obj = _acf_load_object($ctx, $class);
    $field = "${class}_${field_name}";
    $value = $obj->$field;
    if (!$value) {
        if ($data_type == 'integer' ||
            $data_type == 'float') {
            global $app;
            $is_save_null = $app->plugins_config[$plg_name]['object_types'][$class][$field_name]['acf']['save_null'];
            if ($is_save_null) {
                if (!isset($value)) {
                    $value = '';
                }
            }
            else {
                $value = 0;
            }
        }
        else {
            $value = '';
        }
    }
    if ($type == 'datetime' ||
        $type == 'date' ||
        $type == 'time') {
        if ($value) {
            $args['ts'] = $value;
            return $ctx->_hdlr_date($args, $ctx);
        }
        else {
            return '';
        }
    }
    else if ($type == 'select' || $type == 'radio') {
        global $app;
        $options_a = $app->plugins_config[$plg_name]['object_types'][$class][$field_name]['acf']['options'];
        for ($i = 0; $i < count($options_a); $i++) {
            $options[$options_a[$i]['option']] = $options_a[$i]['label'];
        }
        return $options[$value] ? $options[$value] : $value;
    }
    else {
        return $value;
    }
}

function acf_field_asset($args, $content, &$ctx, &$repeat, $class, $field_name, $data_type, $type, $plg_name) {
    $localvars = array('assets', 'asset', '_assets_counter', 'blog', 'blog_id');
    if (!isset($content)) {
        $ctx->localize($localvars);
        $blog_id = $ctx->stash('blog_id');
        $obj = _acf_load_object($ctx, $class);
        $args['no_asset_cleanup'] = 1;
        $args['blog_id'] = $blog_id;
        $field = "${class}_${field_name}";
        if ($obj->$field) {
            $args['id'] = $obj->$field;
        }
        else {
            $ctx->restore($localvars);
            $repeat = false;
            return '';
        }
        $assets = $ctx->mt->db()->fetch_assets($args);
        $ctx->stash('assets', $assets);
        $counter = 0;
    } else {
        $assets = $ctx->stash('assets');
        $counter = $ctx->stash('_assets_counter');
    }
    if ($counter < count($assets)) {
        $asset = $assets[$counter];
        $ctx->stash('asset', $asset);
        $ctx->stash('_assets_counter', $counter + 1);
        $repeat = true;
    } else {
        $ctx->restore($localvars);
        $repeat = false;
    }
    return $content;
}

function acf_field_options($args, $content, &$ctx, &$repeat, $plg_name, $class, $field_name, $data_type, $type, $plg_name) {
    global $app;
    $localvars = array('acf_option_count', '_field_options', '_field_options_counter', '_field_value', 'glue');

    if (!isset($content)) {
        $cfg = $app->stash('plugins_config');
        $field = $cfg[$plg_name]['object_types'][$class][$field_name];
        $ctx->localize($localvars);
        $field_options = $field['acf']['options'];
        $ctx->stash('_field_options', $field_options);
        if (isset($args['glue'])) {
            $glue = $args['glue'];
        } else {
            $glue = '';
        }
        $ctx->stash('glue', $glue);
        $ctx->stash('__out', false);
        $ctx->stash('acf_option_count', count($field_options));
        $obj = _acf_load_object($ctx, $class);
        $field = "${class}_${field_name}";
        $ctx->stash('_field_value', $obj->$field);
        $counter = 0;
    } else {
        $field_options = $ctx->stash('_field_options');
        $counter = $ctx->stash('_field_options_counter');
        $glue = $ctx->stash('glue');
        $out = $ctx->stash('__out');
    }
    if ($counter < count($field_options)) {
        $option = $field_options[$counter];
        if (!is_array($option)) {
            $txt = $app->translate($option);
            $option = array('option' => $txt, 'label' => $txt);
        }
        $ctx->stash('_field_options_counter', $counter + 1);
        $count = $counter + 1;
        $ctx->stash('acf_option_value', $option['option']);
        $ctx->stash('acf_option_label', $option['label']);
        $ctx->__stash['vars']['__counter__'] = $count;
        $ctx->__stash['vars']['__odd__'] = ($count % 2) == 1;
        $ctx->__stash['vars']['__even__'] = ($count % 2) == 0;
        $ctx->__stash['vars']['__first__'] = $count == 1;
        $ctx->__stash['vars']['__last__'] = ($count == count($field_options));
        $repeat = true;
        if (!empty($glue) && !empty($content)) {
            if ($out)
                $content = $glue . $content;
            else
                $ctx->stash('__out', true);
        }
    } else {
        if (!empty($glue) && $out && !empty($content))
            $content = $glue . $content;
        $repeat = false;
        $glue = '';
        $ctx->restore($localvars);
    }
    return $content;
}

function _acf_load_object(&$ctx, $class) {
    $obj = $ctx->stash($class);
    if (!isset($obj)) {
        $entry = $ctx->stash('entry');
        if ($class == 'category') {
            $obj = $entry ? $entry->category() : $ctx->stash('archive_category');
        }
        else if ($class == 'author') {
            $obj = $entry ? $entry->author() : null;
        }
    }
    return $obj;
}

function init_field_options(&$field) {
    global $app;

    if (!is_array($field['acf']['options'])) {
        for ($i = 0; $i < count($field['acf']['options']); $i++) {
            $value = $app->translate($field['acf']['options'][$i]);
            $field['acf']['options'][$i] = array('option' => $value, 'label' => $value);
        }
    }
    else {
        for ($i = 0; $i < count($field['acf']['options']); $i++) {
            $field['acf']['options'][$i]['label'] = $app->translate($field['acf']['options'][$i]['label']);
        }
    }
}

?>
